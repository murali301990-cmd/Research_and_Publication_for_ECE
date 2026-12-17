/* Shared KaTeX helper for all Mathematic World sandboxes (offline, vendor/katex).
   1) Write math as $...$ (inline) or $$...$$ (display) in HTML text, then call mwMath(el).
   2) For older plain-Unicode text use mwUni(str): converts common symbols (ℝ ℚ ℤ ℕ √ ² ³ ≤ ≥ ≠ ≈ ⇒ ⇔ ∈ ∉ ∪ ∩ ∞ π × ± ⊂ ...) into inline KaTeX. */
function mwMath(el){
  if(typeof renderMathInElement!=='function')return;
  renderMathInElement(el||document.body,{delimiters:[{left:'$$',right:'$$',display:true},{left:'$',right:'$',display:false}],throwOnError:false,strict:false});
}
const MW_SYM={'ℝ':'\\mathbb{R}','ℚ':'\\mathbb{Q}','ℤ':'\\mathbb{Z}','ℕ':'\\mathbb{N}','≤':'\\le','≥':'\\ge','≠':'\\ne','≈':'\\approx','⇒':'\\Rightarrow','⇔':'\\iff','→':'\\to','∈':'\\in','∉':'\\notin','⊂':'\\subset','∪':'\\cup','∩':'\\cap','∞':'\\infty','π':'\\pi','φ':'\\varphi','×':'\\times','±':'\\pm','·':'\\cdot','∑':'\\sum','∀':'\\forall','∃':'\\exists','∅':'\\varnothing','∴':'\\therefore','⌊':'\\lfloor','⌋':'\\rfloor','ε':'\\varepsilon','δ':'\\delta','−':'-'};
const MW_SUP={'²':'2','³':'3','⁻':'-','ⁿ':'n','⁴':'4','⁵':'5','⁶':'6','⁷':'7'};
const MW_SUB={'₁':'1','₂':'2','₃':'3','₄':'4','₅':'5','₆':'6','ₙ':'n','₀':'0'};
function mwUni(s){
  if(typeof s!=='string'||s.indexOf('$')>=0)return s; /* already LaTeX */
  const supRe='[²³⁴⁵⁶⁷ⁿ⁻]+',subRe='[₀₁₂₃₄₅₆ₙ]+';
  /* sqrt: √2, √(1² + 1²), √x */
  s=s.replace(/√(\([^()]*\)|[0-9A-Za-zπφ]+)/g,(m,a)=>'$\\sqrt{'+mwUni1(a.replace(/^\(|\)$/g,''))+'}$');
  /* letter/number with superscript or subscript */
  s=s.replace(new RegExp('([A-Za-z0-9\\)])('+supRe+')','g'),(m,b,e)=>'$'+b+'^{'+[...e].map(c=>MW_SUP[c]).join('')+'}$');
  s=s.replace(new RegExp('([A-Za-z])('+subRe+')','g'),(m,b,e)=>'$'+b+'_{'+[...e].map(c=>MW_SUB[c]).join('')+'}$');
  /* single symbols */
  s=s.replace(/[ℝℚℤℕ≤≥≠≈⇒⇔→∈∉⊂∪∩∞π×±·∑∀∃∅∴⌊⌋φ]/g,m=>'$'+MW_SYM[m]+'$');
  return s;
}
function mwUni1(s){return s.replace(/([A-Za-z0-9])([²³])/g,(m,b,e)=>b+'^{'+MW_SUP[e]+'}').replace(/[×·≤≥≈π]/g,m=>MW_SYM[m]+' ')}
/* convert + typeset one element whose innerHTML is plain Unicode text */
function mwTypeset(el){if(!el)return;const h=el.innerHTML,c=mwUni(h);if(c!==h)el.innerHTML=c;mwMath(el)}
