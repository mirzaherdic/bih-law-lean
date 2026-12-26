import BihLaw.Defeasible

/-!
# BIH-2086, cross-check (MH-1828)

Second formalization, written without reading `BihLaw.Findings.Bih2086` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1828 and the text in `corpus/`.

**The cantonal law.** Zakon o prostornom uređenju of Srednjobosanski kanton čl. 92 st. 1: "Uređenje građevinskog zemljišta
finansira se iz općinskoga budžeta, sredstvima ostvarenim iz naknade troškova za uređenje građevinskog zemljišta i iz naknade za
korištenje građevinskog zemljišta (rente) i naknade za pogodnost građevinskog zemljišta, u skladu s važećim Zakonom o građevinskom
zemljištu Federacije Bosne i Hercegovine, te iz drugih sredstava." St. 5: "Sredstva prikupljena na osnovu naknada iz stava (1) ovoga
člana namjenska su i mogu se koristiti isključivo za izradu planske dokumentacije, uređenje građevinskog zemljišta, zaštitu okoliša
i drugo." The chapter is on building land in urban areas (čl. 86 st. 1). 'I drugo' opens the list to purposes it does not name;
only the named ones are encoded, so the permission here is the narrower one and the proof does not rest on those words.

**The federal law** (Zakon o građevinskom zemljištu Federacije BiH). Čl. 63 st. 3, after judgment U-64/17 (94/18) removed the
fee for use: "Sredstva koja se ostvaruju iz naknade za dodijeljeno gradsko građevinsko zemljište na korištenje, naknade za
uređenje gradskog građevinskog zemljišta, koriste se za troškove naknade ranijim vlasnicima, za troškove uređenja zemljišta i
troškove izrade prostorno-planske dokumentacije." Čl. 62 st. 1: who is allotted town building land pays both fees. Čl. 64 st. 1:
the fee for allotted land is the amount for the land taken over and the rent for natural advantages and existing
infrastructure. Čl. 70 st. 1: the development fee covers the real costs of preparing and equipping the land as planned.

**Reading: the federal list is closed.** Čl. 63 st. 3 has no 'isključivo', but it says what the money is used for, in the
indicative these laws use for duties, and ends in no 'i drugo'. The Zakon o budžetima u Federaciji BiH, which covers
municipal budgets (čl. 1), supports this: earmarked revenues are those set under special laws "i čije je korištenje i namjena
utvrđeno tim zakonima" (čl. 47 st. 1), and money paid out 'nezakonito i/ili nenamjenski' must be claimed back (čl. 65 st. 1).
If the list were only of examples there would be no conflict.

**What is not a clash.** Much work that protects the environment is itself land development: green areas, waste water treatment, sanitary landfills and river works are 'opremanje' (čl. 88 st. 1 c, d, g, h).
The federal law pays for that too. The clash is only over protection that is neither development nor a planning document.

**Other rules looked at.** The cantonal article defines the fees by the federal law ('u skladu s važećim Zakonom …'), which says where the money comes from; paragraph 5 on its use has no words that give way to another law. Čl. 63 st. 6 of the federal law puts out of force regulations contrary to it, in a paragraph
on exemption from the fees; it stands in another legal order and does not make the later cantonal paragraph give way in its
own terms. Čl. 81 of the federal Zakon o prostornom planiranju i korištenju zemljišta sends the fees for structures of federal
importance back to the Zakon o građevinskom zemljištu and sets no use of its own. Čl. 83 of the Zakon o građevinskom
zemljištu lets the council introduce the same fees for other building land; čl. 63 st. 3 names town land, so other land is
left out of the federal scope here.
-/

namespace BihLaw.Findings.Bih2086CrossCheck

open BihLaw

/-- What the money was collected as. -/
inductive Fee where
  /-- the amount for land taken over, part of the fee for allotted land (Zakon o građevinskom zemljištu čl. 64 st. 1 item 1) -/
  | preuzetoZemljiste
  /-- the rent for the land's advantages, part of the same fee (čl. 64 st. 1 item 2) -/
  | pogodnost
  /-- the fee for developing the land (čl. 70) -/
  | uredjenje
  /-- the fee for using the land (čl. 73 to 75, without text since 94/18) -/
  | koristenje
  /-- any other revenue -/
  | drugo
  deriving DecidableEq, Repr

/-- Money a municipality holds and is about to spend. -/
structure Situation where
  /-- the municipality is in the canton -/
  inCanton : Bool
  fee : Fee
  /-- the fee was paid for town building land ('gradsko građevinsko zemljište', čl. 2 st. 1, čl. 12) -/
  townLand : Bool
  /-- the land is in an urban area ('u urbanim područjima', čl. 86 st. 1 of the cantonal law) -/
  urbanArea : Bool
  deriving DecidableEq, Repr

/-- What a payment is for. One payment can serve several of these. -/
structure Spending where
  /-- compensation to former owners -/
  formerOwners : Bool
  /-- preparing or equipping building land -/
  development : Bool
  /-- making a planning document -/
  planning : Bool
  /-- protection of the environment -/
  environment : Bool
  deriving DecidableEq, Repr

/-- Čl. 92 st. 5 with st. 1 and čl. 86 st. 1: money collected in the canton, for building land in an urban area, from the fee
for development costs, the fee for use and the fee for advantages. It may be used for planning documents, developing building
land and protecting the environment. In force from the eighth day after 11/14, whose day of publication is not known (September
2014), so `enacted` is left out; the norms are of two legal orders and no rule needs it. -/
def cantonalUse : Norm Situation Spending where
  source :=
    { jurisdiction := .canton "Srednjobosanski", rank := .law
      act := "Zakon o prostornom uređenju"
      gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25"
      article := "čl. 92 st. 5" }
  scope s := s.inCanton = true ∧ s.urbanArea = true ∧ (s.fee = .uredjenje ∨ s.fee = .koristenje ∨ s.fee = .pogodnost)
  deontic := .permission fun _ c => c.planning = true ∨ c.development = true ∨ c.environment = true

/-- Čl. 63 st. 3: money from the fee for allotted town building land (both its parts) and from the fee for developing town
building land. It is used for compensation to former owners, for developing the land and for planning documents, and for
nothing else. No condition on the canton. In force from 16. 5. 2003 (čl. 97). -/
def federalUse : Norm Situation Spending where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)"
      article := "čl. 63 st. 3" }
  enacted := 20030516
  scope s := s.townLand = true ∧ (s.fee = .preuzetoZemljiste ∨ s.fee = .pogodnost ∨ s.fee = .uredjenje)
  deontic := .duty fun _ c => c.formerOwners = true ∨ c.development = true ∨ c.planning = true

/-- A municipality of the canton holds money an investor paid as the fee for developing town building land. -/
def witness : Situation := ⟨true, .uredjenje, true, true⟩

/-- Protection of the environment that is no part of developing building land, such as measuring air quality. -/
def environmentOnly : Spending := ⟨false, false, false, true⟩

/-- The municipality of `witness` wants to pay for environmental protection that is not land development. The cantonal law
lets it use the fee for that; the federal law, which prescribes the fee, keeps the money for three other purposes. The norms are
of two legal orders and neither gives way. -/
theorem conflict : GenuineConflict cantonalUse federalUse :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by unfold cantonalUse witness; decide),
      Norm.applies_of_no_exceptions rfl (by unfold federalUse witness; decide),
      environmentOnly, Or.inr (Or.inr rfl), fun h => by simp [environmentOnly] at h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The clash is only over environmental protection outside the federal purposes: whatever the canton allows and the
federal duty forbids is environmental, and neither development nor planning. -/
theorem only_environment {s : Situation} {c : Spending}
    (ha : c.planning = true ∨ c.development = true ∨ c.environment = true)
    (hn : ∀ g, federalUse.deontic = .duty g → ¬ g s c) :
    c.environment = true ∧ c.development = false ∧ c.planning = false := by
  have h := hn _ rfl
  obtain ⟨f, d, p, e⟩ := c
  cases f <;> cases d <;> cases p <;> cases e <;> simp_all

end BihLaw.Findings.Bih2086CrossCheck
