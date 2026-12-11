(* Font samples for the Rocq conceal glyphs: the characters themselves,
   written out so the fonts can be judged. Nothing here is a conceal rule;
   the rules are previewed in rocq-conceal-preview.v. This is the one file
   that holds non-ASCII text on purpose. *)

(* The Fraktur alphabet. Five capitals - C H I R Z - sit in Letterlike
   Symbols rather than the Fraktur block, the same holes the double-struck
   and script alphabets have. *)
(* 𝔄 𝔅 ℭ 𝔇 𝔈 𝔉 𝔊 ℌ ℑ 𝔍 𝔎 𝔏 𝔐 𝔑 𝔒 𝔓 𝔔 ℜ 𝔖 𝔗 𝔘 𝔙 𝔚 𝔛 𝔜 ℨ *)
(* 𝔞 𝔟 𝔠 𝔡 𝔢 𝔣 𝔤 𝔥 𝔦 𝔧 𝔨 𝔩 𝔪 𝔫 𝔬 𝔭 𝔮 𝔯 𝔰 𝔱 𝔲 𝔳 𝔴 𝔵 𝔶 𝔷 *)

(* Every script letter Unicode has, in alphabetical order, then the digits
   and signs. The subscripts stop at seventeen letters and have no capitals
   at all; the superscript capitals have no S, X, Y or Z. *)
(* x ₐ ₑ ₕ ᵢ ⱼ ₖ ₗ ₘ ₙ ₒ ₚ ᵣ ₛ ₜ ᵤ ᵥ ₓ *)
(* x ᵃ ᵇ ᶜ ᵈ ᵉ ᶠ ᵍ ʰ ⁱ ʲ ᵏ ˡ ᵐ ⁿ ᵒ ᵖ 𐞥 ʳ ˢ ᵗ ᵘ ᵛ ʷ ˣ ʸ ᶻ *)
(* X ᴬ ᴮ ꟲ ᴰ ᴱ ꟳ ᴳ ᴴ ᴵ ᴶ ᴷ ᴸ ᴹ ᴺ ᴼ ᴾ ꟴ ᴿ ᵀ ᵁ ⱽ ᵂ *)
(* x ₀ ₁ ₂ ₃ ₄ ₅ ₆ ₇ ₈ ₉ ₊ ₋ ₌ ₍ ₎ *)
(* x ⁰ ¹ ² ³ ⁴ ⁵ ⁶ ⁷ ⁸ ⁹ ⁺ ⁻ ⁼ ⁽ ⁾ *)

(* Arrows written as the Unicode characters in the source: no rule touches
   them, and they are drawn by the arrow font like the concealed ones. *)
Definition arrows_right := a → b.
Definition arrows_left := a ← b.
