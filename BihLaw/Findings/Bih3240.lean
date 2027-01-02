import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-3240: funeral allowance when a family member of two employed Srednjobosanski kanton police officers dies: to each (KU čl. 47 st. 2) vs to one only (ZPN čl. 20)

Formalized in MH-2239.

Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 7/25; "KU"):
* čl. 47 (heading 'Naknada za slučaj prirodne smrti') st. 2: 'U slučaju smrti člana uže porodice policijskom službeniku isplatit će se novčana naknada u visini 4 (četiri) prosječne neto
  plate ostvarene u Federaciji prema posljednjem objavljenom statističkom podatku.' Čl. 50: a child is a member of the close family.

Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26; "ZPN"):
* čl. 20 as 8/26 wrote it, in force on 4 August 2026; its third to fifth paragraphs are printed '(1)', '(2)', '(3)': 'Naknada iz stava (1) ovog člana isplaćuje se i u slučaju smrti člana uže
  porodice policijskog službenika.' 'Iznos i način ostvarivanja naknade … utvrđuje uredbom Vlada Kantona, u skladu s Kolektivnim ugovorom.' 'Ako u organu državne službe istog nivoa
  vlasti rade dva člana ili više članova porodice, troškovi ukopa iz stava (3) isplaćuju se samo jednom zaposlenom članu porodice.'

Uredba 13/26 čl. 11: the law's payment is 'četiri prosječne neto plate', also for a member of the close family.

**Time.** Before 4 August 2026 the last paragraph spoke of the 'naknada za troškove sahrane', the words of st. 1 (an officer's own death), while the payment for a family member was a
'naknada' of two averages (st. 3); whether it was limited too is not clear. So the witness is under the new text, and then KU applies only if the late extension of 14 July 2026 counts
as a new agreement (BIH-3249): an open term and a hypothesis of `conflict`.

**One payment, not two.** KU's 'novčana naknada' and the law's 'troškovi ukopa' are read as one payment: the law leaves its amount to a decree 'u skladu s Kolektivnim ugovorom', KU has no other
provision on a family member's death, and the decree takes over KU's four averages. An inference; the other reading is a control.

**KU is silent on two employed officers.** Its words give the payment to the officer, so to each. That the law fills the silence is the other reading (`not_genuine_if_law_completes`). The
law's 'u skladu s Kolektivnim ugovorom' covers the amount and the manner, not to how many it is paid, which the next paragraph says itself.

**Priority.** An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1), so KU stands below ZPN. Čl. 97 of the police officials
law lets agreements in where *that* law does not provide otherwise and does not speak of ZPN. KU čl. 5 st. 3 ('Ako je neko pravo iz radnog odnosa različito uređeno Zakonom o radu F BiH ili drugim
zakonima koji definišu radno-pravne odnose, ovim Ugovorom, … primjenjuje se za policijskog službenika povoljnije pravo') is encoded as `overrides`; it stands in the lower act and has no
effect across ranks (`docs/method/conflicts--pay-and-collective-agreements.md`, MH-1070).

Modelling choices.
* Situation: a member of the close family of two police officers dies; both are employed by the ministry, so in a body of one level of government.
* Conduct: what each of the two is paid, in average net salaries of the Federation.
-/

namespace BihLaw.Findings.Bih3240

open BihLaw

set_option maxRecDepth 8000

/-- The death of a person who belongs to the close family of two employed police officers. -/
structure Death where
  day : Date
  /-- 'prirodna smrt' (heading of KU čl. 47) -/
  natural : Bool
  /-- the officers belong to one family ('dva člana ili više članova porodice'), as spouses do -/
  officersOfOneFamily : Bool
  deriving Repr

/-- What the ministry pays each officer, in average net salaries. -/
structure Payment where
  first : Nat
  second : Nat
  deriving DecidableEq, Repr

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 7/25", article }

def zpnSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26", article }

/-- KU čl. 80: applied from 1 May 2025. -/
def kuFrom : Date := { year := 2025, month := 5, day := 1 }

/-- KU čl. 74: one year and 90 more days, so to 29 July 2026 (`kuTo_eq`). -/
def kuTo : Date := { year := 2026, month := 7, day := 29 }

theorem kuTo_eq : ({ year := 2026, month := 4, day := 30 } : Date).addDays 90 = kuTo := by decide

/-- Whether the agreement of 14 July 2026 (8/26) gives KU force again from 1 August 2026, as a new agreement with the old text. As a mere extension it came too late
(FBiH Zakon o radu čl. 140 st. 3, 4); BIH-3249. -/
def newAgreement : OpenTerm Death :=
  { term := "produžava se važenje Kolektivnog ugovora"
    source := { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
                act := "Sporazum o produženju važenja Kolektivnog ugovora za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona",
                gazette := "Službene novine Srednjobosanskog kantona 8/26", article := "čl. 1" }
    decidedBy := "the competent court in a dispute on the application of the agreement (KU čl. 77, Zakon o radu čl. 149)"
    why := "the act calls itself an extension, but the parties may conclude a new agreement at any time and no text says whether an extension agreed too late counts as one" }

def extFrom : Date := { year := 2026, month := 8, day := 1 }
/-- 'do 31. srpnja 2027.' (Croatian edition; the Bosnian one prints 2026, before the first day). -/
def extTo : Date := { year := 2027, month := 7, day := 31 }

/-- 8/26, which wrote the present čl. 20, in force. -/
def newText : Date := { year := 2026, month := 8, day := 4 }

/-- KU čl. 47 st. 2 (quoted above). Conditions: a natural death, in the time KU applies. Compliant: four averages to each police officer whose family member died. -/
def agreement : Norm Death Payment :=
  { source := kuSource "čl. 47 st. 2"
    scope := fun d => d.natural = true ∧
      ((kuFrom ≤ d.day ∧ d.day ≤ kuTo) ∨ (extFrom ≤ d.day ∧ d.day ≤ extTo ∧ newAgreement.Holds d))
    overrides := fun src => src.rank = .law
    deontic := .duty fun _ p => p.first = 4 ∧ p.second = 4 }

/-- ZPN čl. 20, last paragraph (quoted above). Conditions: the present text is in force; two members of the family work in bodies of one level of government. Compliant: only one of them is paid. -/
def law : Norm Death Payment :=
  { source := zpnSource "čl. 20"
    scope := fun d => newText ≤ d.day ∧ d.officersOfOneFamily = true
    deontic := .duty fun _ p => (p.first = 0 ∧ 0 < p.second) ∨ (0 < p.first ∧ p.second = 0) }

/-- The child of two married police officers dies of an illness on 15 September 2026. -/
def witness : Death := { day := { year := 2026, month := 9, day := 15 }, natural := true, officersOfOneFamily := true }

theorem clash (d : Death) : Deontic.Clash agreement.deontic law.deontic d := by
  intro p ⟨h₁, h₂⟩
  have h₁ : p.first = 4 ∧ p.second = 4 := h₁
  have h₂ : (p.first = 0 ∧ 0 < p.second) ∨ (0 < p.first ∧ p.second = 0) := h₂
  omega

theorem agreement_applies (h : newAgreement.Holds witness) : agreement.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr ⟨by decide, by decide, h⟩⟩

theorem law_applies : law.applies witness := Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩

/-- Two police officers are married and their child dies in September 2026. Each is an officer whose family member died, so KU, if it applies then, has four averages paid to each; the law
has the payment made to one of them only. KU stands below the law, and no reconciling rule decides. -/
theorem conflict (h : newAgreement.Holds witness) : GenuineConflict agreement law :=
  ⟨witness, ⟨agreement_applies h, law_applies, clash _⟩, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The rule to apply is the law's: it is the higher one. -/
theorem law_prevails (h : newAgreement.Holds witness) : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    law_applies (agreement_applies h)).2

/-- Control: if the extension is no new agreement, KU does not meet the present text of čl. 20 at all. -/
theorem no_collision_without_extension (d : Death) (h : ¬ newAgreement.Holds d) : ¬ Collide agreement law d := by
  intro hc
  rcases hc.1.1.2 with ⟨_, h₂⟩ | ⟨_, _, h₃⟩
  · exact absurd (show newText ≤ kuTo from Nat.le_trans hc.2.1.1.1 h₂) (by decide)
  · exact h h₃

/-- The two payments read as different ones: KU's allowance and the law's funeral costs, side by side. -/
def agreementApart : Norm Death (Payment × Payment) :=
  { source := agreement.source, scope := agreement.scope, deontic := .duty fun _ p => p.1.first = 4 ∧ p.1.second = 4 }

def lawApart : Norm Death (Payment × Payment) :=
  { source := law.source, scope := law.scope, deontic := .duty fun _ p => (p.2.first = 0 ∧ 0 < p.2.second) ∨ (0 < p.2.first ∧ p.2.second = 0) }

/-- Control: on that reading, not taken, both can be paid. -/
theorem compatible_if_two_payments (d : Death) : ¬ Collide agreementApart lawApart d :=
  fun hc => hc.2.2 (⟨4, 4⟩, ⟨4, 0⟩) ⟨⟨rfl, rfl⟩, Or.inr ⟨by decide, rfl⟩⟩

/-- KU read as silent on two employed officers, a case the law then regulates alone. -/
def agreementCompleted : Norm Death Payment :=
  { agreement with exceptions := [{ source := zpnSource "čl. 20", holds := law.scope }] }

/-- Control: on that reading, not taken, nothing collides. -/
theorem not_genuine_if_law_completes : ¬ GenuineConflict agreementCompleted law :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h.1.2.1.1⟩) h

end BihLaw.Findings.Bih3240
