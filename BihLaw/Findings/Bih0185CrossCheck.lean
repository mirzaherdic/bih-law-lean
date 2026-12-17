import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0185, cross-check (MH-446)

Second formalization, written without reading `BihLaw.Findings.Bih0185` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-obaveznom-zdravstvenom-osiguranju/` and
`corpus/rs/pravilnik-o-postupku-odobravanja-lijecenja-izvan-republike-srpske-i-nacinu-ostvarivanja-zdravstvene-zastite-u-inostranstvu/`.

**The law.** Zakon o obaveznom zdravstvenom osiguranju (Službeni glasnik Republike Srpske 93/22,
132/22, 67/26; no official consolidated text; čl. 63 and 68 as 93/22 enacted them, čl. 62 as 67/26
čl. 27 replaced it):

* čl. 62 st. 1: treatment in an institution outside the Republic "može … odobriti" at the cost of
  compulsory insurance after all possibilities in the Republic are exhausted (st. 2–3: Serbia's contract
  institutions first, then any other); st. 8: persons under 18 are governed by other regulations.
* čl. 63 st. 1: "Konzilijum zdravstvene ustanove tercijarnog nivoa u Republici u okviru obavljanja svoje
  zdravstvene djelatnosti daje Fondu prijedlog za odobravanje liječenja ili sprovođenja dijagnostičkog
  postupka u zdravstvenoj ustanovi izvan Republike."
* čl. 64: the Fund's commission assesses the proposal; the head of the branch decides.
* čl. 68 st. 1: "Zdravstvena ustanova tercijarnog nivoa u hitnim slučajevima van radnog vremena Fonda
  može uputiti osigurano lice u zdravstvenu ustanovu izvan Republike iz člana 62. ovog zakona."
  st. 2: it then submits the proposal within three days; st. 4: if the referral was not justified, the
  referring institution bears the costs.
* čl. 57 st. 4–5: the minister, on the Management Board's proposal, adopts the rulebook on the procedure
  for approving treatment outside the Republic.

**The bylaw.** Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања
здравствене заштите у иностранству (Službeni glasnik Republike Srpske 106/23; adopted under ZZO čl. 57
st. 4; no amendment):

* čl. 8 st. 1: the consilium of a tertiary-level institution gives the Fund the proposal (as the law).
* čl. 14 st. 1: "У хитним случајевима виталне угрожености пацијента и ван радног времена Фонда
  конзилијум здравствене установе секундарног или терцијарног нивоа може упутити осигурано лице у
  здравствену установу изван Републике, у складу са чланом 3. овог правилника."
* čl. 14 st. 2: "У случају из става 1. овог члана, здравствена установа која је упутила пацијента без
  одлагања, а најкасније у року од три дана, доставља Фонду приједлог у складу са чланом 8. став 1."
* čl. 7: persons under 18 are governed by other regulations.

**The collision.** On a Saturday night (outside the Fund's working hours) an adult insured person's
life is in danger; the possibilities in the Republic are exhausted; the consilium of a general hospital
(a secondary-level institution) refers the person to a contract institution in Serbia before any Fund
decision. The bylaw allows that referral. The law allows a referral outside the Republic before the
Fund's decision only to a tertiary-level institution (čl. 68 st. 1), and otherwise only on the Fund's
approval of a tertiary consilium's proposal (čl. 62–64): the secondary institution's referral is
unlawful. A bylaw against its law, neither yielding: genuine (`conflict`); the law is applied
(`law_prevails`).

**Readings.**

* The law's prohibition is read from čl. 62–64 with čl. 68 st. 1: treatment outside the Republic is
  approved by the Fund on a tertiary consilium's proposal, and čl. 68 st. 1 is the one case where an
  institution may refer before the Fund decides, given to "zdravstvena ustanova tercijarnog nivoa" only.
  A secondary-level institution has no power to refer there at the Fund's cost. The conduct is a
  referral outside the Republic made before the Fund's approval.
* The bylaw's "у хитним случајевима виталне угрожености пацијента" is narrower than the law's "u hitnim
  slučajevima"; the witness is a case of both. Whether a patient's life is in danger is a medical fact of
  the case (as "hitni slučaj" is), encoded as a `Bool`; nothing in the conflict turns on how it is decided,
  as both texts need it alike.
* "у складу са чланом 3. овог правилника" (the bylaw) and "u zdravstvenu ustanovu izvan Republike iz
  člana 62." (the law) are the same destination condition (bylaw čl. 3 repeats ZZO čl. 62 st. 1–3), one
  `Bool` in both norms.
* The law names the institution, the bylaw its consilium; a consilium acts for its institution (čl. 63
  st. 1 gives the tertiary consilium the proposal), so the bylaw's consilium of a secondary-level
  institution is a secondary-level institution referring.
* Persons under 18 are outside both (ZZO čl. 62 st. 8, Pravilnik čl. 7), encoded alike.
* Neither text claims priority over the other, and the law gives the minister no power to widen the
  referring institutions (čl. 57 st. 5 delegates the kinds of illness and the manner of health care
  abroad): no `yields`/`overrides`.
* Both govern together from the bylaw's entry into force (published 8 December 2023, in force on the
  eighth day, its čl. 29); the law's čl. 63 and 68 have not changed since 93/22. Not dated in Lean.
-/

namespace BihLaw.Findings.Bih0185CrossCheck

open BihLaw

/-- The level of health care of the referring institution. -/
inductive Level where
  | primary
  | secondary
  | tertiary
  deriving Repr, DecidableEq

/-- An institution in the Republic refers an insured person to an institution outside it. -/
structure Situation where
  /-- the insured person is 18 or older (ZZO čl. 62 st. 8, Pravilnik čl. 7) -/
  adult : Bool
  /-- the destination is an institution outside the Republic of ZZO čl. 62 (Pravilnik čl. 3): the
  possibilities in the Republic are exhausted -/
  destinationUnderArt62 : Bool
  /-- an emergency in which the patient's life is in danger ("хитни случајеви виталне угрожености";
  a case of the law's "hitni slučajevi") -/
  emergencyVitalThreat : Bool
  /-- outside the Fund's working hours -/
  outsideFundWorkingHours : Bool
  /-- the level of the referring institution -/
  level : Level
  /-- the referral is made by the institution's consilium -/
  byConsilium : Bool
  deriving Repr, DecidableEq

/-- What the institution does. -/
structure Conduct where
  /-- it refers the insured person outside the Republic before the Fund has decided -/
  refersBeforeFundApproval : Bool
  deriving Repr, DecidableEq

def zzoSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def pravSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања здравствене заштите у иностранству",
    gazette := "Službeni glasnik Republike Srpske 106/23", article }

/-- ZZO čl. 68 st. 1 with čl. 63 st. 1 and čl. 62 st. 1. Condition: an adult insured person and an
institution "izvan Republike iz člana 62.". Duty: a referral before the Fund's approval (the ordinary
route being the Fund's approval on the proposal of the "Konzilijum zdravstvene ustanove tercijarnog
nivoa") is lawful only by a "Zdravstvena ustanova tercijarnog nivoa u hitnim slučajevima van radnog
vremena Fonda". -/
def lawTertiaryOnly : Norm Situation Conduct :=
  { source := zzoSrc "čl. 68 st. 1; čl. 63 st. 1; čl. 62 st. 1",
    scope := fun s => s.adult = true ∧ s.destinationUnderArt62 = true,
    deontic := .duty fun s c => c.refersBeforeFundApproval = true →
      s.level = .tertiary ∧ s.emergencyVitalThreat = true ∧ s.outsideFundWorkingHours = true }

/-- Pravilnik čl. 14 st. 1 with čl. 3 and čl. 7. Conditions: "У хитним случајевима виталне угрожености
пацијента и ван радног времена Фонда", the "конзилијум здравствене установе секундарног или терцијарног
нивоа", a destination "у складу са чланом 3.", an adult insured. Permission: it "може упутити осигурано
лице у здравствену установу изван Републике". -/
def bylawSecondaryToo : Norm Situation Conduct :=
  { source := pravSrc "čl. 14 st. 1; čl. 3; čl. 7",
    scope := fun s => s.adult = true ∧ s.destinationUnderArt62 = true ∧
      s.emergencyVitalThreat = true ∧ s.outsideFundWorkingHours = true ∧ s.byConsilium = true ∧
      (s.level = .secondary ∨ s.level = .tertiary),
    deontic := .permission fun _ c => c.refersBeforeFundApproval = true }

/-- The witness: the consilium of a secondary-level hospital, outside the Fund's hours, refers an adult
whose life is in danger to an institution outside the Republic, the possibilities in it exhausted. -/
def witness : Situation :=
  { adult := true, destinationUnderArt62 := true, emergencyVitalThreat := true,
    outsideFundWorkingHours := true, level := .secondary, byConsilium := true }

/-- A bylaw against its law, neither yielding: not settled either way. -/
theorem unsettled : ¬ Settled bylawSecondaryToo lawTertiaryOnly ∧ ¬ Settled lawTertiaryOnly bylawSecondaryToo :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem collide : Collide bylawSecondaryToo lawTertiaryOnly witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, Or.inl rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨⟨true⟩, rfl, fun h => by have := (h rfl).1; cases this⟩⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails lawTertiaryOnly bylawSecondaryToo witness :=
  (superior_beats_posterior (a := lawTertiaryOnly) (b := bylawSecondaryToo) rfl (by decide)
    (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- Outside the Fund's working hours, the consilium of a secondary-level hospital refers an adult whose
life is in danger to an institution outside the Republic. Pravilnik čl. 14 st. 1 allows it; ZZO čl. 68
st. 1 allows such a referral only to a tertiary-level institution, so it is unlawful under the law. -/
theorem conflict : GenuineConflict bylawSecondaryToo lawTertiaryOnly :=
  ⟨witness, collide, unsettled⟩

/-- Exactly where they collide: the bylaw's cases referred by a secondary-level institution. -/
theorem collide_iff (s : Situation) :
    Collide bylawSecondaryToo lawTertiaryOnly s ↔
      s.adult = true ∧ s.destinationUnderArt62 = true ∧ s.emergencyVitalThreat = true ∧
        s.outsideFundWorkingHours = true ∧ s.byConsilium = true ∧ s.level = .secondary := by
  constructor
  · intro ⟨⟨⟨h1, h2, h3, h4, h5, h6⟩, _⟩, _, c, hc, hn⟩
    refine ⟨h1, h2, h3, h4, h5, ?_⟩
    rcases h6 with h6 | h6
    · exact h6
    · exact absurd (fun _ => ⟨h6, h3, h4⟩) hn
  · intro ⟨h1, h2, h3, h4, h5, h6⟩
    refine ⟨Norm.applies_of_no_exceptions rfl ⟨h1, h2, h3, h4, h5, Or.inl h6⟩,
      Norm.applies_of_no_exceptions rfl ⟨h1, h2⟩, ⟨true⟩, rfl, fun h => ?_⟩
    have := (h rfl).1
    rw [h6] at this
    cases this

/-- Control: a tertiary-level consilium's referral is lawful under both; no collision. -/
theorem no_collision_tertiary (s : Situation) (h : s.level = .tertiary) :
    ¬ Collide bylawSecondaryToo lawTertiaryOnly s := by
  intro ⟨⟨⟨_, _, h3, h4, _, _⟩, _⟩, _, c, _, hn⟩
  exact hn fun _ => ⟨h, h3, h4⟩

end BihLaw.Findings.Bih0185CrossCheck
