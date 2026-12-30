"""Hand calculations of the PFC power stage (Section 1, module 1.1).

All inputs come from HBPS_Parameter_Register.csv. Writes S1_1_hand.json, which the Simscape check
script and the guide builder read.   Run:  python -X utf8 section1_power_stage.py
"""
import csv, json, math
from pathlib import Path
import numpy as np

PRJ = Path(__file__).resolve().parents[2]
p = {r["symbol"]: float(r["value"]) for r in csv.DictReader(open(PRJ / "00_Project_Management/HBPS_Parameter_Register.csv", encoding="utf-8"))}
Vo, fs, fl = p["V400_nom"], p["f_sw"], 50.0
OE = 79.577                                      # A/m in one oersted
Acu = math.pi / 4 * p["d_wire"] ** 2
rho = lambda T: 1.724e-8 * (1 + 0.00393 * (T - 20))
mu = lambda N, i, le: 0.01 / (0.01 + p["hf60_b"] * (N * np.abs(i) / le / OE) ** p["hf60_c"])
L1 = lambda i: p["AL_pfc"] * p["N_pfc"] ** 2 * mu(p["N_pfc"], i, p["le_pfc"])
L2 = lambda i: p["AL_dm"] * p["N_dm"] ** 2 * mu(p["N_dm"], i, p["le_dm"])
R1 = rho(100) * p["N_pfc"] * p["MLT_pfc"] / Acu
R2 = rho(100) * p["N_dm"] * p["MLT_dm"] / Acu
Rf = R2 + 2 * p["R_cm"] * 1.31                   # both filter chokes at 100 C
r = {}
P400 = p["P_LLC"] / p["eta_LLC"]


def rds(Tj):
    return p["Rds_25"] * (1 + (p["Rds_ratio"] - 1) * (Tj - 25) / 125)


def point(Vac, P=P400, cond=False):
    """cond=True leaves out the losses that a model with ideal switching cannot show.
    Average over one half cycle of the mains, in 2000 steps; the input power is found from the losses."""
    th = (np.arange(2000) + 0.5) / 2000 * math.pi
    Pin, Tj = P * 1.03, 100.0
    for _ in range(30):
        Ipk = math.sqrt(2) * Pin / Vac
        v = math.sqrt(2) * Vac * np.sin(th);  i = Ipk * np.sin(th);  D = 1 - v / Vo
        L = L1(i);  dI = v * D / (L * fs)
        iq2 = np.mean(D * (i ** 2 + dI ** 2 / 12));  id2 = np.mean((1 - D) * (i ** 2 + dI ** 2 / 12));  idav = np.mean((1 - D) * i)
        t_on = p["Q_sw"] * p["R_g_on"] / (p["V_drv"] - p["V_plateau"]);  t_off = p["Q_sw"] * p["R_g_off"] / p["V_plateau"]
        i1 = np.maximum(i - dI / 2, 0);  i2 = i + dI / 2
        q = dict(q_cond=iq2 * rds(Tj), q_on=np.mean(0.5 * Vo * i1) * t_on * fs, q_off=np.mean(0.5 * Vo * i2) * t_off * fs,
                 q_cap=(p["E_oss"] + p["Q_c_sic"] * Vo - p["E_c_sic"]) * fs)
        q["bridge"] = 2 * (p["V_f_br"] * np.mean(i) + p["R_f_br"] * np.mean(i ** 2))
        q["diode"] = p["V_f_sic"] * idav + p["R_f_sic"] * id2
        B = v * D / (2 * fs * p["N_pfc"] * p["Ae_pfc"])
        q["core"] = np.mean(246.54 * B ** 2.218 * (fs / 1e3) ** 1.311) * p["Ve_pfc"] * 1e6 / 1e3
        q["copper"] = np.mean(i ** 2 + dI ** 2 / 12) * R1
        q["filter"] = np.mean(i ** 2) * Rf
        ilf2 = (P / Vo) ** 2 / 2;  ihf2 = id2 - (P / Vo) ** 2 - ilf2
        q["cap"] = ilf2 * p["ESR_100"] + ihf2 * p["ESR_hot"]
        if cond: q.update(q_on=0, q_off=0, q_cap=0, core=0)
        PQ = q["q_cond"] + q["q_on"] + q["q_off"] + q["q_cap"]
        Tj = 100.0 if cond else p["T_hs"] + PQ * (0.55 + p["R_pad"])
        loss = sum(q.values());  Pin = P + loss
    k = 1000
    x = dict(Vac=Vac, Pin=Pin, Irms=Pin / Vac, Ipk=Ipk, Dpk=float(D[k]), Lpk=float(L[k]), dIpk=float(dI[k]), dImax=float(dI.max()), iLmax=float(np.max(i + dI / 2)),
             IQ=math.sqrt(iq2), ID=math.sqrt(id2), IDav=float(idav), Iav=float(np.mean(i)), Icap_lf=math.sqrt(ilf2), Icap_hf=math.sqrt(ihf2),
             Bac=float(B.max()), Bdc=float(k and np.trapezoid(L1(np.linspace(0, i[k], 200)), np.linspace(0, i[k], 200)) / p["N_pfc"] / p["Ae_pfc"]),
             loss=float(loss), eta=P / Pin, PQ=float(PQ), TjQ=float(Tj), Rds=rds(Tj))
    x.update({"P_" + a: float(b) for a, b in q.items()})
    return {a: float(b) for a, b in x.items()}


r["P400"] = P400
r["points"] = {str(int(v)): point(v) for v in (85, 115, 230, 265)}
r["cond"] = {str(int(v)): point(v, cond=True) for v in (85, 230)}
r["p1200"] = point(85, 1200 * 0.95)
w = r["points"]["85"]
r.update(L0=float(L1(0)), L_trip=float(L1(p["I_pfc_trip"])), L_low=float(0.92 * L1(w["iLmax"])), R1=R1, R2=R2, Rf=Rf, L2_pk=float(L2(w["Ipk"])),
         l_wire=p["N_pfc"] * p["MLT_pfc"], J=w["Irms"] / Acu * 1e-6, Acu=Acu,
         B_trip=float(np.trapezoid(L1(np.linspace(0, p["I_pfc_trip"], 300)), np.linspace(0, p["I_pfc_trip"], 300)) / p["N_pfc"] / p["Ae_pfc"]),
         one_layer=math.floor(math.pi * (31.7 - 1.9) / 1.9), fill=p["N_pfc"] * Acu / 789e-6,
         t_on=p["Q_sw"] * p["R_g_on"] / (p["V_drv"] - p["V_plateau"]), t_off=p["Q_sw"] * p["R_g_off"] / p["V_plateau"])
r["S_choke"] = 120 + (210 - 120) * r["fill"] / 0.40      # cm2: datasheet gives 120 bare and 210 at 40 % filling
P1 = w["P_copper"] + w["P_core"];  r["dT_choke"] = (P1 * 1e3 / r["S_choke"]) ** 0.833
r["ripple100"] = P400 / (2 * math.pi * fl * p["C400"] * Vo);  r["ripple100_low"] = r["ripple100"] / 0.8
r["Icap"] = math.hypot(w["Icap_lf"], w["Icap_hf"])
hs = w["PQ"] + w["P_bridge"] + w["P_diode"];  r["P_hs"] = hs;  r["R_hs"] = (p["T_hs"] - p["T_air"]) / hs
r["Tj_bridge"] = p["T_hs"] + w["P_bridge"] * (1.0 + 0.2);  r["Tj_diode"] = p["T_hs"] + w["P_diode"] * (1.38 + p["R_pad"])
# EMI filter, differential mode, third harmonic of the switching frequency (first one above 150 kHz)
f3 = 3 * fs;  w3 = 2 * math.pi * f3
Ldm = r["L2_pk"] + p["L_cm_stray"];  r["Ldm"] = Ldm
worst = 0
for V in (85, 115, 230, 265):
    th = (np.arange(2000) + 0.5) / 2000 * math.pi;  v = math.sqrt(2) * V * np.sin(th);  D = 1 - v / Vo;  i = r["points"][str(V)]["Ipk"] * np.sin(th)
    I3 = np.abs(v * D / (0.92 * L1(i) * fs) * np.sin(3 * math.pi * D) / (9 * math.pi ** 2 * D * (1 - D))) / math.sqrt(2)
    if I3.max() > worst: worst = float(I3.max());  r["emi_V"] = V;  r["I3"] = worst;  r["I3_av"] = float(I3.mean())
dB = lambda x: 20 * math.log10(x)
lim = lambda f, a: a - 10 * math.log10(f / 150e3) / math.log10(500 / 150)
C1 = p["C_in"] + p["C_x1"]
ZC1 = 1 / (1 / (1 / (1j * w3 * C1)) + 1 / (p["R_xd"] + 1 / (1j * w3 * p["C_xd"])));  Z2 = 1 / (1j * w3 * p["C_x2"] + 1 / 100)
Il = abs(ZC1 / (ZC1 + 1j * w3 * Ldm + Z2) * Z2 / 100)
r.update(f3=f3, U_raw=dB(50 * worst / 1e-6), U_raw_av=dB(50 * r["I3_av"] / 1e-6), lim_qp=lim(f3, 66), lim_av=lim(f3, 56), A_dm=-dB(Il))
r["m_qp"] = r["lim_qp"] - (r["U_raw"] - r["A_dm"]);  r["m_av"] = r["lim_av"] - (r["U_raw_av"] - r["A_dm"])
r["f_res"] = 1 / (2 * math.pi * math.sqrt(Ldm * C1));  r["Z_res"] = math.sqrt(Ldm / C1);  r["R_neg"] = 85 ** 2 / w["Pin"]
w1 = 2 * math.pi * fs;  r["att65"] = float(abs(1 + 1j * w1 * Ldm * (1j * w1 * C1 + 1 / (p["R_xd"] + 1 / (1j * w1 * p["C_xd"])))))
Cx = p["C_in"] + p["C_x1"] + p["C_x2"] + p["C_xd"];  r["Cx"] = Cx;  r["I_x"] = 2 * math.pi * fl * Cx * 230;  r["I_x_nom"] = r["points"]["230"]["Irms"]
r["tau_x"] = p["R_xdis"] * Cx;  r["P_xdis"] = 265 ** 2 / p["R_xdis"];  r["I_leak"] = 2 * math.pi * 60 * p["C_y"] * 265
# common mode: how much drain capacitance to earth the filter can carry
V3 = 2 * Vo / (3 * math.pi) / math.sqrt(2);  Acm = w3 ** 2 * p["L_cm"] * 2 * p["C_y"]
allow = 10 ** ((r["lim_av"] - 6) / 20) * 1e-6 / 25 * Acm;  r.update(V3=V3, A_cm=dB(Acm), C_par=allow / (w3 * V3))
# stresses at the trips
r["E_L_trip"] = 0.5 * r["L_trip"] * p["I_pfc_trip"] ** 2;  r["dV_trip"] = r["E_L_trip"] / (p["C400"] * p["V400_ovp"])
r["over_85"] = p["t_trip_max"] * math.sqrt(2) * 85 / r["L_trip"];  r["over_265"] = p["t_trip_max"] * math.sqrt(2) * 265 / r["L_trip"]
r["over_230"] = p["t_trip_max"] * math.sqrt(2) * 230 / r["L_trip"];  r["t_x60"] = r["tau_x"] * math.log(math.sqrt(2) * 265 / 60)
r["L_ctrl"] = (r["L0"] + w["Lpk"]) / 2;  r["Z_peak"] = r["Z_res"] * math.sqrt(2 * (2 + p["C_xd"] / C1)) / (p["C_xd"] / C1)
i = np.linspace(0, 40, 81);  r["curve"] = dict(i=i.tolist(), L=(L1(i) * 1e6).tolist())
(PRJ / "02_Simulations_and_Calculations/Python/S1_1_hand.json").write_text(json.dumps(r, indent=1), encoding="utf-8")
if __name__ == "__main__":
    for V, x in r["points"].items(): print(V, {k: round(v, 5 if abs(v) < .1 else 2) for k, v in x.items()})
    print({k: (float("%.4g" % v) if isinstance(v, float) else v) for k, v in r.items() if k not in ("points", "cond", "p1200", "curve")});  print("1200 W:", round(r["p1200"]["iLmax"], 2), round(r["p1200"]["Pin"]))
