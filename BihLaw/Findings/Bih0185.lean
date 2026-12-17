import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0185: an emergency referral outside RS by the consilium of a secondary-level institution (rulebook 106/23 čl. 14 st. 1) vs a referral before the Fund's approval only by a tertiary-level institution (ZZO čl. 68 st. 1, with čl. 62 st. 1 and čl. 63 st. 1)

Zakon o obaveznom zdravstvenom osiguranju (RS; Službeni glasnik Republike Srpske 93/22, 132/22, 67/26; not an
official consolidated text, the corpus's consolidation; čl. 62 as replaced and čl. 64 as changed by 67/26, čl. 63 and
68 the 93/22 text) and the Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања
здравствене заштите у иностранству (Službeni glasnik Republike Srpske 106/23, no amendment found), adopted by the
Minister of Health and Social Protection under ZZO čl. 57 st. 4 (its preamble). Formalized in MH-443.

The law. Treatment outside RS at the expense of insurance is approved by the Fund ('Osiguranom licu se može na teret
sredstava obaveznog zdravstvenog osiguranja odobriti liječenje … u zdravstvenoj ustanovi izvan Republike nakon što su
iscrpljene sve mogućnosti …', čl. 62 st. 1) on a proposal of 'Konzilijum zdravstvene ustanove tercijarnog nivoa u
Republici' (čl. 63 st. 1), weighed by the commission of čl. 64. The only referral before that approval: 'Zdravstvena
ustanova tercijarnog nivoa u hitnim slučajevima van radnog vremena Fonda može uputiti osigurano lice u zdravstvenu
ustanovu izvan Republike iz člana 62. ovog zakona' (čl. 68 st. 1), with a proposal within three days (st. 2).

The rulebook. 'У хитним случајевима виталне угрожености пацијента и ван радног времена Фонда конзилијум здравствене
установе секундарног или терцијарног нивоа може упутити осигурано лице у здравствену установу изван Републике, у
складу са чланом 3. овог правилника' (čl. 14 st. 1); 'здравствена установа која је упутила пацијента без одлагања, а
најкасније у року од три дана, доставља Фонду приједлог у складу са чланом 8. став 1. овог правилника' (st. 2).

Modelling choices.
* Situation: a referral of an insured person to an institution outside RS: the referring institution's level,
  whether its consilium referred, whether it was an emergency of vital threat, outside the Fund's working hours,
  whether the possibilities in RS were exhausted (rulebook čl. 3, ZZO čl. 62 st. 1), and whether the Fund had
  approved the treatment beforehand.
* Conduct: whether the institution refers the person before the Fund's approval.
* The law norm is čl. 68 st. 1 read *a contrario*, against the rule of čl. 62–64 that the Fund approves first on a
  tertiary consilium's proposal: an institution refers before approval only if it is of the tertiary level, in an
  emergency outside the Fund's hours. This is a reading, put in the citation. The candidate's doubt that the
  rulebook's st. 2 sends the proposal 'у складу са чланом 8. став 1.', which names a tertiary consilium, was weighed:
  it says what the later proposal must be, and does not take back the secondary level's power to refer in st. 1.
* BIH-0186 is a finding on st. 4 of the same article (who bears the costs); this one is on who may refer.
* No priority clause: čl. 57 st. 4–5 delegate to the rulebook the kinds of disease and the manner of care abroad,
  not who may refer without approval, and neither text yields to the other.
-/

namespace BihLaw.Findings.Bih0185

/-- The level of the referring health institution. -/
inductive Level where
  | primary
  | secondary
  | tertiary
  deriving Repr, DecidableEq

/-- A referral of an insured person to a health institution outside RS. -/
structure Referral where
  /-- The level of the referring institution (ZZO čl. 63 st. 1, 68 st. 1; rulebook čl. 14 st. 1). -/
  level : Level
  /-- A consilium of the institution referred (rulebook čl. 14 st. 1). -/
  byConsilium : Bool
  /-- An emergency ('hitni slučajevi', 'хитним случајевима'). -/
  emergency : Bool
  /-- Of vital threat to the patient ('виталне угрожености', rulebook čl. 14 st. 1). -/
  vitalThreat : Bool
  /-- Outside the Fund's working hours ('van radnog vremena Fonda'). -/
  outsideFundHours : Bool
  /-- The possibilities of treatment in RS are exhausted (rulebook čl. 3 st. 1, ZZO čl. 62 st. 1). -/
  rsOptionsExhausted : Bool
  /-- The Fund had approved the treatment before the referral (ZZO čl. 62 st. 1, 64 st. 5). -/
  priorApproval : Bool
  deriving Repr

def zzoSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку одобравања лијечења изван Републике Српске и начину остваривања здравствене заштите у иностранству",
    gazette := "Službeni glasnik Republike Srpske 106/23", article }

/-- ZZO čl. 68 st. 1, read *a contrario*: "Zdravstvena ustanova tercijarnog nivoa u hitnim slučajevima van radnog
vremena Fonda može uputiti osigurano lice u zdravstvenu ustanovu izvan Republike iz člana 62. ovog zakona.", against
čl. 62 st. 1 ("Osiguranom licu se može na teret sredstava obaveznog zdravstvenog osiguranja odobriti liječenje …")
and čl. 63 st. 1 ("Konzilijum zdravstvene ustanove tercijarnog nivoa u Republici … daje Fondu prijedlog za
odobravanje liječenja …").

Conditions encoded: a referral outside RS without the Fund's prior approval. Compliant: the institution refers only
if it is of the tertiary level, in an emergency, outside the Fund's working hours. -/
def lawOnlyTertiary : Norm Referral Bool :=
  { source := zzoSource "čl. 68 st. 1 (a contrario), čl. 62 st. 1, čl. 63 st. 1"
    scope := fun r => r.priorApproval = false
    deontic := .duty fun r refers =>
      refers = true → r.level = .tertiary ∧ r.emergency = true ∧ r.outsideFundHours = true }

/-- Rulebook čl. 14 st. 1: "У хитним случајевима виталне угрожености пацијента и ван радног времена Фонда
конзилијум здравствене установе секундарног или терцијарног нивоа може упутити осигурано лице у здравствену
установу изван Републике, у складу са чланом 3. овог правилника."

Conditions encoded: an emergency of vital threat outside the Fund's hours, a consilium of a secondary- or
tertiary-level institution, the possibilities in RS exhausted (čl. 3), no prior approval (the article's case).
Allows: the referral. -/
def rulebookAllows : Norm Referral Bool :=
  { source := rulebookSource "čl. 14 st. 1"
    scope := fun r => (r.level = .secondary ∨ r.level = .tertiary) ∧ r.byConsilium = true ∧
      r.emergency = true ∧ r.vitalThreat = true ∧ r.outsideFundHours = true ∧ r.rsOptionsExhausted = true ∧
      r.priorApproval = false
    deontic := .permission fun _ refers => refers = true }

/-- Witness: at night, the consilium of a general hospital (secondary level) refers a patient in a life-threatening
condition, which no RS institution can treat, to a contracted institution in Serbia; the Fund has approved nothing. -/
def witness : Referral :=
  { level := .secondary, byConsilium := true, emergency := true, vitalThreat := true, outsideFundHours := true,
    rsOptionsExhausted := true, priorApproval := false }

theorem collide : Collide rulebookAllows lawOnlyTertiary witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl rfl, true, rfl, fun h => Level.noConfusion (h rfl).1⟩

/-- A tertiary-level consilium's emergency referral is allowed by both: nothing collides there. -/
theorem no_collision_tertiary (r : Referral) (h : r.level = .tertiary) :
    ¬ Collide rulebookAllows lawOnlyTertiary r := by
  intro ⟨⟨⟨_, _, he, _, ho, _⟩, _⟩, _, c, _, hn⟩
  exact hn fun _ => ⟨h, he, ho⟩

/-- The witness in words: outside the Fund's hours, a general hospital's consilium refers a patient in a
life-threatening condition, whom no RS institution can treat, to a contracted institution in Serbia, before any
approval of the Fund. Rulebook čl. 14 st. 1 allows the referral. ZZO čl. 68 st. 1 lets only a tertiary-level
institution refer before the Fund's approval, against the rule of čl. 62–64. The referral honours the rulebook and
breaks the law. The rulebook is a bylaw of the law, neither yields to the other, and specialis and posterior do not
reach across ranks: the collision is genuine. -/
theorem conflict : GenuineConflict rulebookAllows lawOnlyTertiary :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (r : Referral) (ha : lawOnlyTertiary.applies r) (hb : rulebookAllows.applies r) :
    Prevails lawOnlyTertiary rulebookAllows r :=
  (superior_beats_posterior (a := lawOnlyTertiary) (b := rulebookAllows) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0185
