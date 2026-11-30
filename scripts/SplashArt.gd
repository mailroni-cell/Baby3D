# TipTop - SplashArt.gd - signed: Claude Sonnet 5.5 30/11/2026
extends RefCounted

const BG := """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 900" width="1600" height="900">
<defs>
<linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#5ec3ff"/><stop offset="0.55" stop-color="#a6e4ff"/><stop offset="1" stop-color="#d5f7e0"/></linearGradient>
<linearGradient id="h1" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8fe3a2"/><stop offset="1" stop-color="#5cc982"/></linearGradient>
<linearGradient id="h2" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#a8ecb4"/><stop offset="1" stop-color="#74d493"/></linearGradient>
<radialGradient id="sun" cx="0.35" cy="0.35" r="0.75"><stop offset="0" stop-color="#fff7b0"/><stop offset="0.6" stop-color="#ffd23c"/><stop offset="1" stop-color="#ffb300"/></radialGradient>
</defs>
<rect width="1600" height="900" fill="url(#sky)"/>
<circle cx="1384" cy="174" r="174" fill="#ffd63c" opacity="0.14"/>
<circle cx="1384" cy="174" r="146" fill="#ffd63c" opacity="0.25"/>
<circle cx="1384" cy="174" r="120" fill="url(#sun)"/>
<g fill="none" stroke-width="26" opacity=".55"><path d="M250 560 A420 420 0 0 1 1090 560" stroke="#ff7a7a"/><path d="M276 560 A394 394 0 0 1 1064 560" stroke="#ffd36b"/><path d="M302 560 A368 368 0 0 1 1038 560" stroke="#7be08f"/><path d="M328 560 A342 342 0 0 1 1012 560" stroke="#6bb8ff"/></g>
<path d="M0 640 Q300 520 620 620 T1250 600 T1600 590 V900 H0Z" fill="url(#h2)"/>
<path d="M0 740 Q380 640 800 730 T1600 700 V900 H0Z" fill="url(#h1)"/>
<path d="M0 600 Q200 470 430 580 T860 560 T1300 540 T1600 560 V700 H0Z" fill="#9be7b2" opacity=".7"/>
<g fill="#ff8fb3"><circle cx="150" cy="800" r="14"/><circle cx="410" cy="835" r="11"/><circle cx="1180" cy="810" r="14"/><circle cx="1460" cy="780" r="11"/></g>
<g fill="#fff6a8"><circle cx="150" cy="800" r="5"/><circle cx="410" cy="835" r="4"/><circle cx="1180" cy="810" r="5"/><circle cx="1460" cy="780" r="4"/></g>
<g><rect x="92" y="560" width="22" height="110" rx="8" fill="#b2744a"/><circle cx="103" cy="540" r="62" fill="#4fcf7a"/><circle cx="68" cy="574" r="42" fill="#5fdc88"/><circle cx="140" cy="572" r="44" fill="#45c471"/><circle cx="92" cy="522" r="16" fill="#ff6b6b"/><circle cx="130" cy="556" r="14" fill="#ff6b6b"/><circle cx="70" cy="566" r="13" fill="#ff6b6b"/></g>
<g><rect x="1478" y="540" width="24" height="130" rx="8" fill="#b2744a"/><circle cx="1490" cy="520" r="70" fill="#f9b84a"/><circle cx="1448" cy="560" r="46" fill="#ffc863"/><circle cx="1534" cy="558" r="48" fill="#eaa63a"/></g>
<g><rect x="1330" y="600" width="16" height="80" rx="6" fill="#b2744a"/><circle cx="1338" cy="585" r="46" fill="#a98bff"/><circle cx="1308" cy="612" r="30" fill="#b9a0ff"/><circle cx="1370" cy="612" r="32" fill="#9a7bf2"/></g>
<g><rect x="220" y="610" width="70" height="56" rx="6" fill="#fff1cf"/><path d="M210 614 L255 570 L300 614Z" fill="#ff7a7a"/><rect x="243" y="632" width="22" height="34" rx="5" fill="#8a5a3c"/><rect x="226" y="624" width="14" height="14" rx="3" fill="#8fd6ff"/></g>
<g><rect x="1130" y="620" width="64" height="50" rx="6" fill="#d8f0ff"/><path d="M1120 624 L1162 584 L1204 624Z" fill="#4fa3ff"/><rect x="1152" y="640" width="20" height="30" rx="5" fill="#8a5a3c"/></g>
<circle cx="60" cy="780" r="10" fill="#ff6b9d"/><circle cx="60" cy="780" r="4" fill="#fff6a8"/><circle cx="120" cy="830" r="10" fill="#ffd23c"/><circle cx="120" cy="830" r="4" fill="#fff6a8"/><circle cx="300" cy="800" r="10" fill="#ffffff"/><circle cx="300" cy="800" r="4" fill="#fff6a8"/><circle cx="520" cy="820" r="10" fill="#b07cff"/><circle cx="520" cy="820" r="4" fill="#fff6a8"/><circle cx="640" cy="790" r="10" fill="#ff9f43"/><circle cx="640" cy="790" r="4" fill="#fff6a8"/><circle cx="760" cy="845" r="10" fill="#ff6b9d"/><circle cx="760" cy="845" r="4" fill="#fff6a8"/><circle cx="900" cy="800" r="10" fill="#ffd23c"/><circle cx="900" cy="800" r="4" fill="#fff6a8"/><circle cx="1020" cy="835" r="10" fill="#ffffff"/><circle cx="1020" cy="835" r="4" fill="#fff6a8"/><circle cx="1260" cy="845" r="10" fill="#b07cff"/><circle cx="1260" cy="845" r="4" fill="#fff6a8"/><circle cx="1330" cy="790" r="10" fill="#ff9f43"/><circle cx="1330" cy="790" r="4" fill="#fff6a8"/><circle cx="1560" cy="830" r="10" fill="#ff6b9d"/><circle cx="1560" cy="830" r="4" fill="#fff6a8"/><circle cx="1520" cy="860" r="10" fill="#ffd23c"/><circle cx="1520" cy="860" r="4" fill="#fff6a8"/><circle cx="700" cy="720" r="10" fill="#ffffff"/><circle cx="700" cy="720" r="4" fill="#fff6a8"/><circle cx="250" cy="860" r="10" fill="#b07cff"/><circle cx="250" cy="860" r="4" fill="#fff6a8"/>
<g fill="#fff" stroke="#e7d2a8" stroke-width="3"><rect x="1010" y="700" width="14" height="52" rx="5"/><rect x="1050" y="700" width="14" height="52" rx="5"/><rect x="1090" y="700" width="14" height="52" rx="5"/><rect x="1000" y="716" width="120" height="10" rx="4"/><rect x="1000" y="736" width="120" height="10" rx="4"/></g>
</svg>"""
const RAYS := """<svg xmlns="http://www.w3.org/2000/svg" viewBox="-100 -100 200 200" width="400" height="400"><g stroke="#ffd23c" stroke-width="7" stroke-linecap="round" opacity=".8"><line x1="0" y1="-70" x2="0" y2="-94"/><line x1="0" y1="70" x2="0" y2="94"/><line x1="-70" y1="0" x2="-94" y2="0"/><line x1="70" y1="0" x2="94" y2="0"/><line x1="49" y1="49" x2="66" y2="66"/><line x1="-49" y1="49" x2="-66" y2="66"/><line x1="49" y1="-49" x2="66" y2="-66"/><line x1="-49" y1="-49" x2="-66" y2="-66"/></g></svg>"""
const BALLOON := """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 60 90" width="120" height="180"><ellipse cx="30" cy="30" rx="24" ry="28" fill="%s"/><ellipse cx="22" cy="20" rx="7" ry="10" fill="#fff" opacity=".5"/><path d="M30 58 Q24 72 30 88" stroke="#fff" fill="none" stroke-width="2"/></svg>"""
const FLY := """<svg xmlns="http://www.w3.org/2000/svg" viewBox="-22 -17 44 34" width="88" height="68"><ellipse cx="-10" cy="-4" rx="11" ry="13" fill="%s"/><ellipse cx="10" cy="-4" rx="11" ry="13" fill="%s"/><ellipse cx="-8" cy="9" rx="7" ry="8" fill="%s" opacity=".85"/><ellipse cx="8" cy="9" rx="7" ry="8" fill="%s" opacity=".85"/><rect x="-1.5" y="-10" width="3" height="22" rx="1.5" fill="#5a3d6b"/></svg>"""
const STAR := """<svg xmlns="http://www.w3.org/2000/svg" viewBox="-10 -10 20 20" width="40" height="40"><path d="M0-9L2.6-2.6 9 0 2.6 2.6 0 9-2.6 2.6-9 0-2.6-2.6Z" fill="#fff6a8"/></svg>"""

static func tex(svg: String, scale: float) -> ImageTexture:
	var img := Image.new()
	img.load_svg_from_string(svg, scale)
	return ImageTexture.create_from_image(img)
