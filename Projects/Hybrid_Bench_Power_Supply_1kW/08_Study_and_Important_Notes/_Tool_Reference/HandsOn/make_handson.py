"""Build a hands-on Simulink/Simscape guide (PDF and self-contained HTML) from an HTML template.

The guides hold no MATLAB code: every block, setting and wire is placed with the mouse.

Usage: python make_handson.py [template.html ...]     (default: every template in this folder)

Tokens in a template:
  {{build:N}}              what Step N adds: a table of blocks and settings, then the wires.
                           {{blocks:N}} and {{wires:N}} give one half. The source is
                           figures/<slug>/design.json, exported from the tested model step by step.
  <read> ... </read>       "Read it on the scope": quantity | how to read it | value
                           Every number in "value" must be in what the tested run of that step printed
                           (figures/<slug>/run_output.txt); start the value with "!" to skip this check.
  <given> ... </given>     symbol | value | meaning | name=number (what to type in Simulink)
  <calc> ... </calc>       hand calculation:  "# title", "eq: a = b = c" (one line per "="),
                           "chk: name = expression ~ result" (recalculated here), other lines are text
  {{runs:k|head|head...}}  the k-th table that the tested run of this step printed
  {{fig:file.png|caption}} a figure from figures/<slug>/; optional third part "-Name1,Name2" hides neighbours in a vector drawing; "top" (circuit) or "bottom"
                           (equation model), or "x0,y0,x1,y1" (0..1), crops it
  {{tex:...}}              inline formula      {{TEX:...}}  formula on its own line
                           (inside a formula write nested closing braces as "} }", with a space)
  <masktable> ... </masktable>   component mask table, one line per setting:
      # component | library path
      block field | mask parameter | symbol | default | unit | meaning | initialization formula
      A mask parameter of "-" is a fixed setting typed inside the block. Every other name and default
      is checked against build_*.m, and every parameter of that mask must appear.
The first line of a template is <!-- script: path/from/project/to/HandsOn.m -->
"""
import base64
import html, io, json, math, re, shutil, subprocess, sys, tempfile, time
from pathlib import Path
from PIL import Image, ImageFilter

HERE = Path(__file__).resolve().parent
NOTES = HERE.parents[1]                       # 08_Study_and_Important_Notes
PROJECT = NOTES.parent
KATEX = PROJECT.parent / "Mathematic_World/09_Interactive_Sandboxes/vendor/katex/katex.min.js"
EDGE = Path("C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe")


def sections(text, head):
    parts = re.split(head, text, flags=re.M)
    return {int(n): body.strip("\n") for n, body in zip(parts[1::2], parts[2::2])}


def formulas(items):
    js = ("const k=require(process.argv[1]);const a=JSON.parse(require('fs').readFileSync(0,'utf8'));"
          "process.stdout.write(JSON.stringify(a.map(x=>k.renderToString(x.t,"
          "{displayMode:x.d,output:'mathml',throwOnError:true}))))")
    r = subprocess.run(["node", "-e", js, str(KATEX)], input=json.dumps(items), text=True,
                       capture_output=True, encoding="utf-8")
    assert r.returncode == 0, r.stderr[:600]
    return json.loads(r.stdout)


def mask_info(folder):
    """Parameter defaults of the masked block, from build_*.m."""
    src = next(folder.glob("build_*.m")).read_text(encoding="utf-8").replace("\r\n", "\n")
    src = src[src.index("function createMask"):]
    table = src[src.index("p = {"):src.index("};", src.index("p = {"))]
    params = dict(re.findall(r"^\s*'(\w+)',\s*'[^']*',\s*'([^']*)'", table, flags=re.M))
    params.update(re.findall(r"'popup', 'Name', '(\w+)'.*?'Value', '([^']*)'", src, flags=re.S))
    return params


def mask_table(text, params):
    head = ["Block field", "Parameter name", "Symbol", "Default value", "Unit", "Physical meaning",
            "Mask initialization formula"]
    rows, seen = [], set()
    for line in filter(None, map(str.strip, text.split("\n"))):
        if line.startswith("# "):
            name, path = line[2:].split(" | ")
            rows.append(f'<tr class="grp"><td colspan="7"><b>{name}</b> &nbsp; {path.replace(">", "&gt;")}</td></tr>')
            continue
        f = [x.strip() for x in line.split(" | ")]
        assert len(f) == 7, line
        if f[1] != "-":
            assert params.get(f[1]) == f[3], f"{f[1]}: table says {f[3]}, build script says {params.get(f[1])}"
            seen.add(f[1])
        name = f"<code>{f[1]}</code>" if f[1] != "-" else "fixed" if f[6] == "-" else "calculated"
        form = "used as it is" if f[6] == "=" else f"<code>{f[6]}</code>" if f[6] != "-" else "none"
        rows.append(f"<tr><td>{f[0]}</td><td>{name}</td><td>{f[2]}</td><td>{f[3]}</td><td>{f[4]}</td>"
                    f"<td>{f[5]}</td><td>{form}</td></tr>")
    assert seen == set(params), f"missing from the mask table: {set(params) - seen}"
    ths = "".join(f'<th style="width:{w}%">{h}</th>' for h, w in zip(head, (15, 13, 8, 9, 6, 25, 24)))
    return f'<table class="mask"><thead><tr>{ths}</tr></thead>{"".join(rows)}</table>'


SKIP = {"auto_seed", "PulseType", "IconShape", "NumberOfTableDimensions", "InternalRulePriority", "RndMeth",
        "ActiveDisplayString", "Title", "ZeroCross", "Port", "InitialConditionSetting"}
SIM = {"DiscretePulseGenerator": "Sources > Pulse Generator", "Step": "Sources > Step", "Constant": "Sources > Constant",
       "Sum": "Math Operations > Add", "Gain": "Math Operations > Gain", "Product": "Math Operations > Product",
       "MinMax": "Math Operations > MinMax", "Trigonometry": "Math Operations > Trigonometric Function", "Integrator": "Continuous > Integrator",
       "Saturate": "Discontinuities > Saturation", "Scope": "Sinks > Scope",
       "Switch": "Signal Routing > Switch", "Goto": "Signal Routing > Goto", "From": "Signal Routing > From",
       "UnitDelay": "Discrete > Unit Delay", "ZeroOrderHold": "Discrete > Zero-Order Hold",
       "DiscreteIntegrator": "Discrete > Discrete-Time Integrator", "Relay": "Discontinuities > Relay",
       "Sin": "Sources > Sine Wave", "Sqrt": "Math Operations > Sqrt", "TransportDelay": "Continuous > Transport Delay", "Lookup_n-D": "Lookup Tables > 1-D Lookup Table",
       "Display": "Sinks > Display", "Mux": "Signal Routing > Mux", "Demux": "Signal Routing > Demux",
       "Selector": "Signal Routing > Selector", "Abs": "Math Operations > Abs", "Delay": "Discrete > Delay", "TransferFcn": "Continuous > Transfer Fcn",
       "ManualSwitch": "Signal Routing > Manual Switch", "SumOfElements": "Math Operations > Sum of Elements", "Signum": "Math Operations > Sign",
       "Memory": "Discrete > Memory", "Bias": "Math Operations > Bias", "Math": "Math Operations > Math Function",
       "Quantizer": "Discontinuities > Quantizer", "RateLimiter": "Discontinuities > Rate Limiter", "DiscreteFilter": "Discrete > Discrete Filter",
       "DiscreteFir": "Discrete > Discrete FIR Filter", "Logic": "Logic and Bit Operations > Logical Operator", "RelationalOperator": "Logic and Bit Operations > Relational Operator",
       "DataTypeConversion": "Signal Attributes > Data Type Conversion", "Terminator": "Sinks > Terminator"}
FL = {"Electrical Reference": "Connectors & References", "Voltage Sensor": "Sensors & Transducers",
      "Current Sensor": "Sensors & Transducers", 
      "DC Voltage Source": "Electrical Sources", "Ideal Transformer": "Electrical Elements", "Mutual Inductor": "Electrical Elements"}
TWO = {"LConn 1": "(+)", "RConn 1": "(−)"}
SENSOR = lambda q: {"LConn 1": "(+)", "RConn 1": q, "RConn 2": "(−)"}
ARRIVES = {"Voltage Source": 1, "DC Voltage Source": 1, "Controlled Voltage Source": 1, "Controlled Current Source": 1, "Current Source": 1, "Voltage Sensor": 1, "Electrical Reference": 1,
           "Pulse Voltage Source": 1, "Pulse Current Source": 1}            # blocks that come out of the library turned down
PINS = {"Diode": {"LConn 1": "anode", "RConn 1": "cathode"},
        "MOSFET (Ideal, Switching)": {"LConn 1": "gate", "RConn 1": "drain", "RConn 2": "source"},
        "N-Channel MOSFET": {"LConn 1": "gate", "RConn 1": "drain", "RConn 2": "source"},
        "IGBT (Ideal, Switching)": {"LConn 1": "gate", "RConn 1": "collector", "RConn 2": "emitter"},
        "Controlled Voltage Source": {"LConn 1": "(+)", "RConn 1": "control", "RConn 2": "(−)"},
        "Controlled Current Source": {"LConn 1": "arrow end", "RConn 1": "control", "RConn 2": "other end"},
        "Voltage Sensor": SENSOR("V"), "Current Sensor": SENSOR("I"),
        "SPST Switch": {"LConn 1": "control", "LConn 2": "contact 1", "RConn 1": "contact 2"},
        "Ideal Transformer": {"LConn 1": "1+", "LConn 2": "1−", "RConn 1": "2+", "RConn 2": "2−"},
        "Mutual Inductor": {"LConn 1": "1+", "LConn 2": "1−", "RConn 1": "2+", "RConn 2": "2−"},
        "Electrical Reference": {"LConn 1": ""}, "Connection Label": {"LConn 1": ""}, "Solver Configuration": {"RConn 1": ""},
        "Simulink-PS Converter": {"1": "input", "RConn 1": "output"},
        "PS-Simulink Converter": {"LConn 1": "input", "1": "output"}}


def as_list(x):
    return x if isinstance(x, list) else [x]


def load_design(path):
    """Steps of the tested model. Every To Workspace block Log_X is shown as a Scope block Scope_X."""
    steps, four, data = {}, [], json.loads(path.read_text(encoding="utf-8"))
    first = data[0].get("model")
    LAST = max(s["step"] for s in data if s.get("model") == first)     # the step that adds the 4-channel Scope
    ends = lambda s: s["wires"][len(s["wires"]) // 2:]
    if len({s["step"] for s in data if s.get("model") == first and any(c.startswith("Scope/") for c in ends(s))}) == 1:
        LAST = 0                                                       # wired in one step: show it there
    for s in data:
        n, blocks, w = s["step"], {}, s["wires"]
        for b in as_list(s["blocks"]):
            f = b["set"]
            k = len(f) // 3
            b["set"] = [(f[i], f[k + i], f[2 * k + i]) for i in range(k) if f[i] not in SKIP]
            if b["type"] == "ConnectionLabel":
                b["lib"] = "nesl_utility/Connection Label"
            if b["type"] in ("Step", "Sin"):
                b["set"] = [x for x in b["set"] if x[0] != "SampleTime"]
            if b["type"] == "Sum" and ("Inputs", "+") in [(x[0], x[2]) for x in b["set"]]:   # one input, a whole list
                b.update(type="SumOfElements", set=[])
            if b["type"] == "Switch":            # the library block already comes with these
                b["set"] = [x for x in b["set"] if x[0] not in ("Criteria", "InputSameDT", "SaturateOnIntegerOverflow")]
            have = {x[0] for x in b["set"]}
            if b["type"] in ("Mux", "Display", "Abs", "Bias"):   # only what a reader must change in the library block
                b["set"] = [x for x in b["set"] if x[0] not in ("DisplayOption", "Decimation", "SaturateOnIntegerOverflow")]
            if b["type"] == "Mux" and "Inputs" not in have:
                b["set"].append(("Inputs", "Number of inputs", "4"))
            if b["type"] == "Selector" and "Indices" not in have:
                b["set"].append(("Indices", "Index", "1"))
            if ("vc_priority", "None") in [(x[0], x[2]) for x in b["set"]]:
                b["set"] = [(x[0], x[1], "None") if x[0] == "vc_specify" else x for x in b["set"] if x[0] != "vc_priority"]
            if b["type"] == "ToWorkspace":
                b.update(name=b["name"].replace("Log", "Scope"), type="Scope", set=[])
            elif b["name"] == "Scope" and n < LAST:
                continue
            blocks[b["name"]] = b
        pairs = [(a.replace("Log", "Scope"), c.replace("Log", "Scope"))
                 for a, c in zip(w[:len(w) // 2], w[len(w) // 2:])]
        to4 = [p for p in pairs if p[1].startswith("Scope/")]
        if n < LAST:
            four += to4
            pairs = [p for p in pairs if p not in to4]
        else:
            pairs = four + pairs
        steps[n] = {"blocks": blocks, "wires": pairs, "model": s.get("model", "")}
    return steps


def library(b):
    lib = b["lib"]
    if lib.startswith("built-in/"):
        return "Simulink > " + SIM[b["type"]]
    if lib.startswith("simulink/"):
        return "Simulink > " + " > ".join(lib.split("/")[1:])
    name = lib.split("/")[-1]
    if lib.startswith("nesl_utility/"):
        return "Simscape > Utilities > " + name
    if lib.startswith("fl_lib/") and "Electrical Sources" in lib:       # not in the Simscape Electrical branch
        return "Simscape > Foundation Library > Electrical > Electrical Sources > " + name
    if lib.startswith("fl_lib/"):
        return f"Simscape > Electrical > {FL[name]} > {name}"
    if "Additional Components" in lib:
        return "Simscape > Electrical > Sources > " + name
    return "Simscape > Electrical > " + " > ".join(lib.split("/")[1:])


def setting(key, prompt, value):
    prompt = prompt.strip().rstrip(":")
    target = {"vc": "Capacitor voltage", "i_L": "Inductor current"}
    if key.endswith("_specify"):
        return f"<b>Initial Targets</b>: tick <b>{target[key[:-8]]}</b>, Priority {'None' if value == 'None' else 'High'}"
    if key in target:
        return f"{target[key]}, Value = <code>{html.escape(value)}</code>"
    prompt = "Output signal unit" if key == "Unit" else prompt
    if key.startswith("diode_"):
        prompt = "Body diode: " + prompt
    if value.startswith("ee.enum.diode.recoveryParam."):
        value = {"peakcharge": "Use peak reverse current and reverse recovery charge", "off": "Do not model charge dynamics"}[value.split(".")[-1]]
    if value in ("on", "true") and key != "GotoTag":         # a tag may be called "on"
        return f"tick <b>{html.escape(prompt)}</b>"
    if value in ("off", "false"):
        return f"untick <b>{html.escape(prompt)}</b>"
    return f"{html.escape(prompt)} = <code>{html.escape(value)}</code>"


def same_model(design, n):
    """Only the steps that work in the same model as step n."""
    return {k: s for k, s in design.items() if s["model"] == design[n]["model"]}


def block_table(design, n, extra):
    design = same_model(design, n)
    now, before = design[n]["blocks"], design[max(k for k in design if k < n)]["blocks"] if min(design) < n else {}
    rows, changed = {}, []
    for name, b in now.items():
        if b["type"] == "SubSystem" and b["lib"].startswith("built-in"):
            continue
        old = before.get(name)
        if old and old["set"] != b["set"]:
            changed += [f"<b>{name}</b>: {setting(*x)}" for x in b["set"] if x not in old["set"]]
        if not old:
            sets = [setting(*x) for x in b["set"]] + extra.get(name, [])
            have = {x[0] for x in b["set"]}
            if "vc_specify" in have and "vc" not in have:
                sets.append("Capacitor voltage, Value = <code>0</code> (already the default)")
            if b["type"] == "MinMax" and "Function" not in have:
                sets.insert(0, "Function = <code>min</code> (already the default)")
            turn = ("right", "down", "left", "up").index(b["orient"])
            turn = (turn - ARRIVES.get(b["lib"].split("/")[-1], 0)) % 4 or ""
            row = ("<br>".join(sets) or "keep the defaults", turn)
            rows.setdefault(library(b), {}).setdefault(row, []).append(name)   # blocks with the same settings share a row
    order = sorted(rows, key=lambda x: (not x.startswith("Simscape > El"), not x.startswith("Simscape")))
    out = []
    for lib in order:
        for i, ((sets, turn), names) in enumerate(rows[lib].items()):
            name = ", ".join(names)
            cell = f'<td rowspan="{len(rows[lib])}">{html.escape(lib)}</td>' if not i else ""
            k = kind(now[names[0]]["lib"])
            out.append(f"<tr><td>{chip(k) if k else ''}<b>{name}</b></td>{cell}<td>{sets}</td><td>{turn}</td></tr>")
    res = ""
    if out:
        res = (f'<table class="mask{" short" if len(out) < 11 else ""}"><thead><tr><th style="width:15%">Name</th><th style="width:33%">Library</th>'
               '<th>Set</th><th style="width:10%">Press <kbd>Ctrl</kbd>+<kbd>R</kbd></th></tr></thead>'
               + "".join(out) + "</table>")
    if changed:
        res += "<p>Change: " + "; ".join(changed) + ".</p>"
    return res


PORTS = {}                                    # names of the ports of a subsystem: <!-- ports Block: in 1=a 2=b out 1=c -->


def pin(design, n, p, out=False):
    name, port = p.split("/")
    if name in PORTS:
        return f"<b>{name}</b> {PORTS[name]['out' if out else 'in'][port]}", ""
    b = design[n]["blocks"].get(name) or next(design[k]["blocks"][name] for k in sorted(design, reverse=True)
                                              if name in design[k]["blocks"])
    kind = b["lib"].split("/")[-1]
    if b["lib"].startswith(("ee_lib", "fl_lib", "nesl")):
        lab = PINS.get(kind, TWO)[port]
        return f"<b>{name}</b> {lab}".strip(), lab
    return f"<b>{name}</b>", port


def wire_list(design, n):
    design = same_model(design, n)
    count = {}
    for m in design:
        if m <= n:
            for _, c in design[m]["wires"]:
                nm, pt = c.split("/")
                count.setdefault(nm, set()).add(pt)
    groups = {}
    def source(a):                               # a Demux has several outputs, so say which one
        name, port = a.split("/")
        many = any(design[k]["blocks"].get(name, {}).get("type") == "Demux" for k in design)
        return pin(design, n, a, True)[0] + (f" output {port}" if many else "")
    for a, c in design[n]["wires"]:
        dst, port = pin(design, n, c)
        name = c.split("/")[0]
        b = next(design[k]["blocks"][name] for k in sorted(design) if k >= n and name in design[k]["blocks"]) \
            if any(name in design[k]["blocks"] and k >= n for k in design) else {"type": "", "lib": "", "set": []}
        if port.isdigit() and len(count[name]) > 1:
            sign = dict((x[0], x[2]) for x in b["set"]).get("Inputs", "") if b["type"] == "Sum" else ""
            dst += f" input {port}" + (f" ({sign[int(port) - 1].replace('-', '−')})" if sign else "")
        groups.setdefault(source(a), []).append(dst)
    items = "".join(f"<li>{a} → {', '.join(c)}</li>" for a, c in groups.items())
    return f'<p class="wh"><b>Wires.</b> Drag from the first pin to the next. Tick them off as you go.</p><ul class="wires">{items}</ul>'


def read_table(text, printed):
    rows = []
    for line in filter(None, map(str.strip, text.split("\n"))):
        q, how, val = [x.strip() for x in line.split(" | ")]
        if val.startswith("!"):
            val = val[1:].strip()
        else:
            for x in re.findall(r"\d+(?:\.\d+)?", re.sub(r"<[^>]+>|\{\{.*?\}\}", "", val)):
                assert re.search(rf"(?<![\d.]){re.escape(x)}(?![\d]|\.\d)", printed), f"{x} is not in the run output: {line}"
        rows.append(f"<tr><td>{q}</td><td>{how}</td><td>{val}</td></tr>")
    return ('<table class="read"><thead><tr><th style="width:32%">Quantity</th><th>How to read it</th>'
            f'<th style="width:25%">You should get</th></tr></thead>{"".join(rows)}</table>')


def runs_table(spec, printed):
    """The k-th table that a tested step printed, with readable column heads ("-" leaves a column out)."""
    k, *heads = spec.split("|")
    lines = printed.split("\n")
    start = [i for i, x in enumerate(lines) if re.fullmatch(r"[\s_]+", x) and "_" in x][int(k) - 1]
    rows = []
    for x in lines[start + 1:]:
        if not x.strip():
            if rows:
                break
            continue
        if not re.fullmatch(r"[\s\d.+-]+", x):
            break
        rows.append(x.split())
    assert rows and all(len(r) == len(heads) for r in rows), spec
    keep = [i for i, h in enumerate(heads) if h != "-"]
    return ('<table class="read"><thead><tr>' + "".join(f"<th>{heads[i]}</th>" for i in keep) + "</tr></thead>"
            + "".join("<tr>" + "".join(f"<td>{r[i].replace('-', '−')}</td>" for i in keep) + "</tr>" for r in rows) + "</table>")


def split_gap(im, part):
    """Cut a model picture at its widest empty band: "top" is the circuit, "bottom" the equation model."""
    g = im.convert("L").point(lambda v: 255 if v < 250 else 0)
    full = [y for y in range(g.height) if g.crop((0, y, g.width, y + 1)).getbbox()]
    a, b = max(zip(full, full[1:]), key=lambda p: p[1] - p[0])
    im = im.crop((0, 0, im.width, a + 1) if part == "top" else (0, b, im.width, im.height))
    x = im.convert("L").point(lambda v: 255 if v < 250 else 0).getbbox()
    return im.crop((max(x[0] - 12, 0), max(x[1] - 12, 0), min(x[2] + 12, im.width), min(x[3] + 12, im.height)))


def given_table(text, env):
    rows = []
    for line in filter(None, map(str.strip, text.split("\n"))):
        sym, val, mean, num = [x.strip() for x in line.split(" | ")]
        name, x = num.split("=")
        env[name] = float(x)
        rows.append(f"<tr><td>{{{{tex:{sym}}}}}</td><td>{val}</td><td><code>{x}</code></td><td>{mean}</td></tr>")
    return ('<table class="given"><thead><tr><th style="width:14%">Symbol</th><th style="width:16%">Value</th>'
            f'<th style="width:20%">Type in Simulink</th><th>What it is</th></tr></thead>{"".join(rows)}</table>')


def calc(text, env):
    out, k = [], 0
    for line in filter(None, map(str.strip, text.split("\n"))):
        if line.startswith("# "):
            k += 1
            out.append(f"<p class='ct'><b>{k}. {line[2:]}</b></p>")
        elif line.startswith("eq: "):
            lhs, *rest = line[4:].split(" = ")
            row = lambda a, b: f"<tr><td>{a}</td><td>{b}</td></tr>"
            tex = lambda x: "{{tex:" + re.sub(r"\}(?=\})", "} ", r"\displaystyle " + x) + (" }}" if x.endswith("}") else "}}")
            if not rest:                                      # a formula with another sign, such as "about equal"
                lhs, sign, right = re.split(r" (\\approx|\\ge|\\le) ", lhs)
                out.append(f'<table class="calc">{row(tex(lhs), tex(sign + " " + right))}</table>')
                continue
            out.append('<table class="calc">' + "".join(row(tex(lhs) if not i else "", tex("= " + x))
                                                        for i, x in enumerate(rest)) + "</table>")
        elif line.startswith("chk: "):
            name, expr = line[5:].split(" = ", 1)
            expr, want = expr.split(" ~ ")
            env[name] = eval(expr, {"sqrt": math.sqrt, "pi": math.pi, "exp": math.exp, "log": math.log, "sin": math.sin, "cos": math.cos, "tan": math.tan, "asin": math.asin, "acos": math.acos, "atan": math.atan, "min": min}, env)
            assert abs(env[name] - float(want)) <= 0.006 * abs(float(want)), f"{line}: got {env[name]}"
        else:
            out.append(f"<p>{line}</p>")
    return "\n".join(out)



KINDS = json.loads((HERE / "block_colors.json").read_text(encoding="utf-8"))      # the same list colours the drawings


def kind(lib):
    lib = re.sub(r"\s+", " ", lib)
    if re.search(r"Reference$|Solver Configuration|Mux$|Demux$|port$", lib):
        return None
    return next((k for k in KINDS if re.search(k["match"], lib)), None)


def chip(k):
    return f'<i class="chip" style="background:{k["fill"]};border-color:{k["line"]}"></i>'


LEGEND = '<p class="legend">' + " ".join(f'<span>{chip(k)}{k["name"]}</span>' for k in KINDS) + "</p>"


def extent(part):
    """Box around one element of a drawing."""
    a, b, c, d, e, f = map(float, re.search(r'matrix\(([^)]*)\)', part)[1].split(","))
    s = re.search(r'<text[^>]*font-size="([\d.]+)"[^>]*textLength="([\d.]+)" x="([-\d.]+)" y="([-\d.]+)"', part)
    if s:
        z, w, x, y = map(float, s.groups())
        pts = [(x, y - 0.8 * z), (x + w, y + 0.2 * z), (x, y + 0.2 * z), (x + w, y - 0.8 * z)]
    else:
        n = [float(x) for x in re.findall(r"-?[\d.]+(?:e-?\d+)?", " ".join(re.findall(r' (?:d|points)="([^"]*)"', part)))]
        pts = list(zip(n[::2], n[1::2])) or [(0, 0)]
    xs, ys = [a * x + c * y + e for x, y in pts], [b * x + d * y + f for x, y in pts]
    return min(xs), min(ys), max(xs), max(ys)


def segments(part):
    """The straight pieces of a wire, each as a box. Closed shapes and text have none."""
    d = re.search(r' (?:d|points)="([^"]*)"', part)
    if not d or 'fill="none"' not in part or "z" in d[1] or "C" in d[1]:
        return []
    a, b, c, e, x0, y0 = map(float, re.search(r'matrix\(([^)]*)\)', part)[1].split(","))
    n = [float(x) for x in re.findall(r"-?[\d.]+(?:e-?\d+)?", d[1])]
    q = [(a * x + c * y + x0, b * x + e * y + y0) for x, y in zip(n[::2], n[1::2])]
    return [(min(u[0], v[0]), min(u[1], v[1]), max(u[0], v[0]), max(u[1], v[1])) for u, v in zip(q, q[1:])]


def drawing(path, crop, hide=()):
    """A part of a vector drawing. Blocks that the crop would cut are left out, and empty margins are trimmed."""
    info = json.loads(path.with_suffix(".json").read_text(encoding="utf-8"))
    dx, dy, w, h = info["frame"]
    a, b, c, d = map(float, crop.split(",")) if crop else (-1, -1, 2, 2)
    box = (a * w + dx, b * h + dy, c * w + dx, d * h + dy)
    gone = []
    for k in info["blocks"]:
        x0, y0, x1, y1 = k["pos"]
        if k["name"] in hide or x0 < box[0] - 2 or y0 < box[1] - 2 or x1 > box[2] + 2 or y1 > box[3] + 2:
            gone.append((x0 - 7, y0 - 7, x1 + 7, y1 + 7))
            n, cx, cy = 3 * len(k["name"]) + 6, (x0 + x1) / 2, (y0 + y1) / 2
            gone.append({"top": (cx - n, y0 - 16, cx + n, y0), "left": (x0 - 2 * n - 6, cy - 9, x0, cy + 9),
                         "right": (x1, cy - 9, x1 + 2 * n + 6, cy + 9)}.get(k["label"], (cx - n, y1, cx + n, y1 + 16)))
    stay = {k["name"]: k for k in info["blocks"] if not any(isinstance(g, tuple) and g[:2] == (k["pos"][0] - 7, k["pos"][1] - 7) for g in gone)}
    parts = re.findall(r"<g .*?</g>", path.read_text(encoding="utf-8"), re.S)
    # The wires of hidden blocks go too, with all their branches and dots
    near = lambda u, v: u[0] < v[2] + 3 and v[0] < u[2] + 3 and u[1] < v[3] + 3 and v[1] < u[3] + 3
    dead, lines = [(k["pos"][0] - 9, k["pos"][1] + 4, k["pos"][2] + 9, k["pos"][3] - 4) for k in info["blocks"] if k["name"] in hide], [(p, segments(p)) for p in parts] if hide else []
    lines, wiped = [(p, s) for p, s in lines if s], set()
    while True:
        new = [(p, s) for p, s in lines if p not in wiped and any(near(u, v) for u in s for v in dead)]
        if not new:
            break
        for p, s in new:
            wiped.add(p)
            dead += s
    keep, ink, names = [], [], []
    for part in parts:
        if part in wiped or (dead and max(extent(part)[2] - extent(part)[0], extent(part)[3] - extent(part)[1]) < 9
                             and any(near(extent(part), v) for v in dead)):
            continue
        x0, y0, x1, y1 = extent(part)
        s = re.search(r'font-family="Arial[^>]*>([^<]+)</text>', part)
        k = stay.get(html.unescape(s[1]).strip()) if s else None
        if k and abs((x0 + x1) / 2 - (k["pos"][0] + k["pos"][2]) / 2) < (x1 - x0 + k["pos"][2] - k["pos"][0]) / 2 + 20 \
                and k["pos"][1] - 25 < y1 and y0 < k["pos"][3] + 25 and not (k["pos"][1] < y0 and y1 < k["pos"][3] and k["pos"][0] < x0 and x1 < k["pos"][2]):
            names.append((part, k, (x0, y0, x1, y1)))
            continue
        if x1 < box[0] or y1 < box[1] or x0 > box[2] or y0 > box[3] or (x1 - x0 > 0.98 * w and y1 - y0 > 0.9 * h):
            continue
        cx, cy = (x0 + x1) / 2, (y0 + y1) / 2
        if any(g[0] <= cx <= g[2] and g[1] <= cy <= g[3] and x1 - x0 <= g[2] - g[0] + 2 and y1 - y0 <= g[3] - g[1] + 2 for g in gone):
            continue
        vx, vy = min(x1, box[2]) - max(x0, box[0]), min(y1, box[3]) - max(y0, box[1])
        if max(vx, vy) < 32 and max(x1 - x0, y1 - y0) > max(vx, vy) + 3:      # only the end of a wire reaches into the picture
            continue
        keep.append(part)
        ink.append((max(x0, box[0]), max(y0, box[1]), min(x1, box[2]), min(y1, box[3])))

    # The wider the drawing, the larger the names, as long as they touch no other block, name or wire
    wide = max(q[2] for q in ink) - min(q[0] for q in ink)
    want = min(1.8, max(1, wide / 480))
    wires = [s for part in keep for s in segments(part)]
    done = [q for _, _, q in names]
    hit = lambda a, b: a[0] < b[2] and b[0] < a[2] and a[1] < b[3] and b[1] < a[3]
    for n, (part, k, q) in enumerate(names):
        x0, y0, x1, y1 = q
        l, t, r, b = k["pos"]
        w2, h2, cx, cy = (x1 - x0) / 2, (y1 - y0) / 2, (l + r) / 2, (t + b) / 2

        def place(side, f):
            x, y = {"right": (r + 4 + w2 * f, cy), "left": (l - 4 - w2 * f, cy), "top": (cx, t - 2 - h2 * f)}.get(side, (cx, b + 2 + h2 * f))
            if side == k["label"]:      # stay where Simulink has put it
                x = {"right": x0 + w2 * f, "left": x1 - w2 * f}.get(side, (x0 + x1) / 2)
                y = {"right": (y0 + y1) / 2, "left": (y0 + y1) / 2, "top": y1 - h2 * f}.get(side, y0 + h2 * f)
            return x - w2 * f, y - h2 * f, x + w2 * f, y + h2 * f

        def bad(z):
            return (3 * sum(hit(z, e) for m, e in enumerate(done) if m != n) + sum(hit(z, e) for e in wires)
                    + 3 * sum(hit(z, e["pos"]) for e in stay.values() if e is not k))

        sizes = [want - 0.1 * i for i in range(int((want - 1) / 0.1) + 1)] + [1]
        sides = [k["label"]] + [s for s in ("bottom", "top", "right", "left") if s != k["label"]]
        tries = [(sides[0], f) for f in sizes if f >= min(want, 1.3)] + [(s, f) for f in sizes for s in sides]
        side, f = next((c for c in tries if not bad(place(*c))), None) or min(tries, key=lambda c: (bad(place(*c)), -c[1]))
        new = done[n] = place(side, f)
        halo = re.sub(r'<text[^>]*?(?= font-family)', '<text class="halo"', part)      # a white copy below, so that wires do not cross the letters
        keep.append(f'<g class="name" transform="matrix({f:g},0,0,{f:g},{new[0] - x0 * f:g},{new[1] - y0 * f:g})">{halo}{part}</g>')
        ink.append(new)
    x0, y0, x1, y1 = (f(q) for f, q in zip((min, min, max, max), zip(*ink)))
    wide, high = x1 - x0 + 8, y1 - y0 + 8
    return (f'<svg class="model" role="img" viewBox="{x0 - 4:.1f} {y0 - 4:.1f} {wide:.1f} {high:.1f}" '
            f'style="width:{min(100, wide * 0.21):.1f}%">' + "".join(keep) + "</svg>")


def build(template):
    slug = template.stem
    figs = HERE / "figures" / slug
    text = template.read_text(encoding="utf-8")
    script = PROJECT / re.match(r"<!-- script: (.+?) -->", text).group(1)
    outs = sections((figs / "run_output.txt").read_text(encoding="utf-8"), r"^######## %% Step (\d+)[^\n]*\n?")
    design = load_design(figs / "design.json")
    extra = {m[0]: m[1].split(";;") for m in re.findall(r"<!-- extra (\w+): (.+?) -->\n", text)}
    text = re.sub(r"<!-- extra .+? -->\n", "", text)
    PORTS.clear()
    for name, a, b in re.findall(r"<!-- ports (\w+): in (.+?) out (.+?) -->\n", text):
        PORTS[name] = {"in": dict(x.split("=") for x in a.split()), "out": dict(x.split("=") for x in b.split())}
    text = re.sub(r"<!-- ports .+? -->\n", "", text)

    first = [LEGEND]

    def fig(m):
        name, cap, *crop = m.group(1).split("|")
        big = ' class="big"' if "big" in crop else ""     # may fill most of a page
        crop = [c for c in crop if c != "big"]
        if (figs / name).with_suffix(".svg").exists():
            return (f'<figure{big}>{drawing((figs / name).with_suffix(".svg"), next((c for c in crop if c[0] != "-"), ""), "".join(c[1:] for c in crop if c[0] == "-").split(","))}'
                    f'{first.pop() if first else ""}<figcaption>{cap}</figcaption></figure>')
        im = Image.open(figs / name).convert("RGB")
        if crop and crop[0] in ("top", "bottom"):
            im = split_gap(im, crop[0])
        elif crop:
            a, b, c, d = map(float, crop[0].split(","))
            im = im.crop((int(a * im.width), int(b * im.height), int(c * im.width), int(d * im.height)))
        if re.fullmatch(r"m\d+\.png", name):
            im = im.filter(ImageFilter.MinFilter(3))          # thicker lines, readable in print
        buf = io.BytesIO()
        im.quantize(64).save(buf, "PNG", optimize=True)
        data = base64.b64encode(buf.getvalue()).decode()
        return (f'<figure{big}><img alt="{html.escape(re.sub("<[^>]+>", "", cap))}" '
                f'src="data:image/png;base64,{data}"><figcaption>{cap}</figcaption></figure>')

    if "<masktable>" in text:
        params = mask_info(script.parent)
        text = re.sub(r"<masktable>(.*?)</masktable>", lambda m: mask_table(m.group(1), params), text, flags=re.S)
    env = {}
    text = re.sub(r"<given>(.*?)</given>", lambda m: given_table(m.group(1), env), text, flags=re.S)
    text = re.sub(r"<calc>(.*?)</calc>", lambda m: calc(m.group(1), env), text, flags=re.S)
    parts = re.split(r"(?=<h2[^>]*>Step \d+\.)", text)
    for i, part in enumerate(parts):
        n = re.match(r"<h2[^>]*>Step (\d+)\.", part)
        printed = outs.get(int(n.group(1)), "") if n else "\n".join(outs.values())
        parts[i] = re.sub(r"<read>(.*?)</read>", lambda m: read_table(m.group(1), printed), part, flags=re.S)
        parts[i] = re.sub(r"\{\{runs:(.+?)\}\}", lambda m: runs_table(m.group(1), printed), parts[i])
    text = "".join(parts)
    text = re.sub(r"\{\{(?:build|blocks):(\d+)\}\}", lambda m: block_table(design, int(m.group(1)), extra)
                  + (f"{{{{wires:{m.group(1)}}}}}" if "build" in m.group(0) else ""), text)
    text = re.sub(r"\{\{wires:(\d+)\}\}", lambda m: wire_list(design, int(m.group(1))), text)
    text = re.sub(r"\{\{fig:(.+?)\}\}", fig, text)
    text = re.sub(r"\{\{svg:([\w.]+)\}\}", lambda m: (figs / m.group(1)).read_text(encoding="utf-8"), text)   # pictures of figures_*.py
    found = re.findall(r"\{\{(tex|TEX):(.+?)\}\}(?!\})", text)
    done = iter(formulas([{"t": t, "d": k == "TEX"} for k, t in found]))
    text = re.sub(r"\{\{(?:tex|TEX):(.+?)\}\}(?!\})", lambda m: (f'<div class="eq">{next(done)}</div>' if m.group(0)[2] == "T" else next(done)), text)
    left = re.search(r"\{\{(?:code:|out:|build:|fig:|tex:|TEX:|init)", text)
    assert not left, f"unreplaced token near: {text[left.start():left.start() + 60]}"
    text = text.replace("<!-- css -->", f"<style>{(HERE / 'handson.css').read_text(encoding='utf-8')}</style>")
    text = re.sub(r"^<!-- script:.*?-->\n", "", text)

    page = NOTES / "HTML" / f"{slug}_HandsOn_RevA.html"
    pdf = NOTES / "PDF" / f"{slug}_HandsOn_RevA.pdf"
    page.write_text(text, encoding="utf-8")
    if "<!-- html only -->" in text:                      # this guide has no PDF
        print(f"{page.name}: {page.stat().st_size // 1024} KB")
        return
    new = Path(tempfile.mkdtemp()) / pdf.name
    subprocess.run([str(EDGE), "--headless", "--disable-gpu", "--no-pdf-header-footer",
                    "--virtual-time-budget=5000", f"--print-to-pdf={new}", page.as_uri()],
                   capture_output=True, timeout=120)
    assert new.exists(), "Edge did not write the PDF"
    for wait in (1, 2, 4, 8, 0):              # OneDrive or a viewer can hold the old PDF for a moment
        try:
            shutil.copyfile(new, pdf)
            break
        except PermissionError:
            assert wait, f"{pdf.name} is open in another program. The new PDF is {new}"
            time.sleep(wait)
    print(f"{pdf.name}: {pdf.stat().st_size // 1024} KB")


if __name__ == "__main__":
    for t in [Path(a) for a in sys.argv[1:]] or sorted(HERE.glob("HBPS_*.html")):
        build(t.resolve())
