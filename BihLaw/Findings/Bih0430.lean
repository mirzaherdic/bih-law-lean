import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-0430: the Government of the Federation to adopt the regulation on hiring in the public sector "u roku od 90 dana od dana stupanja na snagu ovog zakona", a period that ended before the duty was written

Federacija BiH, Zakon o radu (Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24; amendments applied in
`corpus/`, no official consolidated text), čl. 20a, inserted by 89/18 čl. 2: st. 2 requires a compulsory public
advertisement before hiring in federal, cantonal and municipal bodies, public institutions and companies and
companies the public sector holds more than 50 % of; st. 3 obliges the Government of the Federation, and st. 4 the
cantonal governments (`defect_st4`), to adopt within 90 days "od dana stupanja na snagu ovog zakona" the regulation
on that hiring procedure.

**The reading.** Inside the act, "ovaj zakon" is the Zakon o radu of 2016, whose entry into force čl. 184 fixes:
"Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u ”Službenim novinama Federacije BiH”." (26/16, the issue
of 6 April 2016, the gazette's act list; in force 14 April 2016). Read so (`Reading.act`), the 90 days ended on
13 July 2016, nearly a year before the House of Peoples voted 89/18 (1 June 2017; the House of Representatives on
10 July 2018: the Parliament's list of laws adopted in 2014–2018, "Usvojeni zakoni_odluke_2014_2018") and more
than two years before 89/18 entered into force (17 November 2018, the eighth day after the issue of 9 November 2018,
its čl. 15). 89/18 has fifteen articles: čl. 1 to 14 amend or insert provisions of the law, čl. 15 fixes its entry
into force; no provision of its own sets the period (read in the Parliament's adopted text). The other reading
(`Reading.amendingLaw`) counts from 89/18's entry into force; the duty is then meetable (`amendingLaw_meetable`).
The finding rests on the first reading, as BIH-0409, BIH-0410 and BIH-0421 to BIH-0428 do.
-/

namespace BihLaw.Findings.Bih0430

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 26/16: the issue of 6 April 2016 (the gazette's act list), in force on the eighth day after publication
(čl. 184). -/
def published26 : Date := ⟨2016, 4, 6⟩
def inForce26 : Date := published26.addDays 8
theorem inForce26_eq : inForce26 = ⟨2016, 4, 14⟩ := by decide +kernel

/-- 89/18: voted by the House of Peoples on 1 June 2017 and by the House of Representatives on 10 July 2018 (the
Parliament's list of adopted laws), the issue of 9 November 2018 (the gazette's act list), in force on the eighth day
after publication (its čl. 15). -/
def votedFirst89 : Date := ⟨2017, 6, 1⟩
def published89 : Date := ⟨2018, 11, 9⟩
def inForce89 : Date := published89.addDays 8
theorem inForce89_eq : inForce89 = ⟨2018, 11, 17⟩ := by decide +kernel

/-- The last day of the 90 days "od dana stupanja na snagu ovog zakona", on each reading. -/
def deadline : Reading → Date
  | .act => inForce26.addDays 90
  | .amendingLaw => inForce89.addDays 90

theorem deadline_act : deadline .act = ⟨2016, 7, 13⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2019, 2, 15⟩ := by decide +kernel

/-- A government on a day. -/
structure Situation where
  /-- čl. 20a st. 3: "Vlada Federacije Bosne i Hercegovine" -/
  federalGovernment : Bool
  /-- čl. 20a st. 4: "Vlade kantona" -/
  cantonalGovernment : Bool
  /-- the government has already adopted the regulation on the procedure of st. 2 (then nothing is left to do) -/
  regulationAdopted : Bool
  /-- the day of the situation -/
  day : Date

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24",
    article }

/-- čl. 20a st. 3: "Vlada Federacije Bosne i Hercegovine (u daljnjem tekstu: Vlada Federacije), će u roku od 90 dana
od dana stupanja na snagu ovog zakona, donijeti propis kojim će propisati postupak prijema u radni odnos iz stava (2)
ovog člana u zavodima, agencijama, direkcijama i upravnim organizacijama, pravnim licima s javnim ovlaštenjima na
teritoriji Federacije, u javnim ustanovama i javnim preduzećima čiji je osnivač Federacija, te u privrednim društvima
u kojima Federacija učestvuje sa više od 50% ukupnog kapitala."

Conditions encoded: the addressee is the Government of the Federation, on a day the paragraph governs (from 89/18's
entry into force, 17 November 2018; the article did not exist before). No exception is written elsewhere.

Complying (conduct: the day the regulation is adopted): a Government that has already adopted it needs nothing
(counting it as complying only helps compliance); otherwise the regulation is adopted on a calendar day no later than
the last day of the 90 days, and not before the first House voted the provision whose procedure it regulates
(1 June 2017): a regulation of "postupak prijema u radni odnos iz stava (2) ovog člana" cannot be adopted under a
provision no House has yet voted. Any later bound (the second House's vote, entry into force) only makes compliance
harder. -/
def regulateAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 20a st. 3",
    enacted := 20181117,
    scope := fun s => s.federalGovernment = true ∧ inForce89 ≤ s.day,
    deontic := .duty fun s d => s.regulationAdopted = true ∨ (d.Valid ∧ d ≤ deadline r ∧ votedFirst89 ≤ d) }

/-- The paragraph on the reading the finding rests on. -/
def regulate : Norm Situation Date := regulateAt .act

/-- The witness: the Government of the Federation on 17 November 2018, the day čl. 20a enters into force, with no
regulation on the procedure of st. 2 adopted (its Uredba o postupku prijema u radni odnos u javnom sektoru came in
13/19). The paragraph governs it; complying would need the regulation adopted by 13 July 2016 and not before
1 June 2017, and no day is both. -/
def witness : Situation :=
  { federalGovernment := true, cantonalGovernment := false, regulationAdopted := false, day := ⟨2018, 11, 17⟩ }

theorem defect : ImpossibleDuty regulate := by
  refine (impossibleDuty_iff (n := regulate) rfl).2
    ⟨witness, ⟨⟨rfl, by decide +kernel⟩, by simp [regulate, regulateAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := votedFirst89) (by decide +kernel) ⟨h1, h2⟩

/-- Control: counted from 89/18's entry into force (to 15 February 2019), the duty can be met in every situation it
governs (the regulation adopted on 20 December 2018, for instance). -/
theorem amendingLaw_meetable : ¬ ImpossibleDuty (regulateAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := regulateAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2018, 12, 20⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

/-- čl. 20a st. 4: "Vlade kantona će u roku od 90 dana od dana stupanja na snagu ovog zakona, donijeti propis kojim
će propisati postupak prijema u radni odnos iz stava (2) ovog člana u zavodima, agencijama, direkcijama i upravnim
organizacijama, pravnim licima s javnim ovlaštenjima na teritoriji kantona, grada ili općine, …"

Conditions encoded: the addressee is a cantonal government, on a day the paragraph governs (from 17 November 2018).
Complying as in st. 3. -/
def regulateCantonAt (r : Reading) : Norm Situation Date :=
  { source := src "čl. 20a st. 4",
    enacted := 20181117,
    scope := fun s => s.cantonalGovernment = true ∧ inForce89 ≤ s.day,
    deontic := .duty fun s d => s.regulationAdopted = true ∨ (d.Valid ∧ d ≤ deadline r ∧ votedFirst89 ≤ d) }

/-- st. 4 on the same reading is impossible too, for a cantonal government without the regulation on 17 November
2018. -/
theorem defect_st4 : ImpossibleDuty (regulateCantonAt .act) := by
  refine (impossibleDuty_iff (n := regulateCantonAt .act) rfl).2
    ⟨{ witness with federalGovernment := false, cantonalGovernment := true },
      ⟨⟨rfl, by decide +kernel⟩, by simp [regulateCantonAt]⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact absurd h (by decide)
  · exact not_between (a := deadline .act) (b := votedFirst89) (by decide +kernel) ⟨h1, h2⟩

theorem st4_amendingLaw_meetable : ¬ ImpossibleDuty (regulateCantonAt .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := regulateCantonAt .amendingLaw) rfl
    fun _ _ => ⟨⟨2018, 12, 20⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih0430
