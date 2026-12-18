import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0462: re-appointment of the director of a health institution in Županija Posavska for a third mandate: allowed with no limit since 7/26 (ŽP Zakon o zdravstvenoj zaštiti čl. 42 st. 2) vs 'ali najviše za još jedan mandatni period' (FBiH Zakon o zdravstvenoj zaštiti čl. 66 st. 12)

Županija Posavska: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26; 6/03 with the
three amending laws applied in `corpus/`, not an official consolidation). Federation: Zakon o zdravstvenoj zaštiti
(Službene novine Federacije BiH 46/10, 75/13; 75/13 replaces only čl. 53). Formalized in MH-591.

Amendment history of the cantonal text (`scripts/corpus/amendments/canton-posavski-zakon-o-zdravstvenoj-zastiti.json`).
* 1/13 čl. 4 replaced čl. 42 by the federal formula: st. 2 'Po isteku mandata ista osoba može, na temelju javnoga
  oglasa, ponovno biti imenovana za ravnatelja u istoj zdravstvenoj ustanovi, ali najviše za još jedno mandatno
  razdoblje.'
* 7/26 čl. 16 (issue of 5 June 2026; in force on the eighth day after publication, 7/26 čl. 29: 13 June 2026) deleted
  ', ali najviše za još jedno mandatno razdoblje'. From 13 June 2026 st. 2 reads: 'Po isteku mandata ista osoba može,
  na temelju javnoga oglasa, ponovno biti imenovana za ravnatelja u istoj zdravstvenoj ustanovi.'
The federal čl. 66 st. 11–12 are the text of 46/10. The collision exists only from 13 June 2026; before it the two texts
said the same (`no_collision_before_7_26`). The witness is a re-appointment of the autumn of 2026.

Do a permission and a bar add up here ('bars add up', BIH-0402)? Two bars on appointment add up: a candidate who meets
neither can be appointed under both, and leaving out one who meets either honours both. A **general** permission ('may
be appointed') next to a bar of another text adds up too, where it can be read as saying only that this text does not
forbid the appointment. Čl. 42 st. 2 is not such a permission for the third mandate: it is the very sentence that
carried the limit, and 7/26 struck the limit out of it, so since 13 June 2026 the permission expressly takes in the
re-appointment of a director whose second mandate has expired, which the federal sentence of identical structure
forbids. Read so, the cantonal text allows exactly what the federal one forbids, and the two do not add up. That reading
decides the claim; it is stated in `explanation`. The other reading (the deletion only removes the cantonal bar and
leaves the federal one to govern) would make the 2026 amendment change nothing where it was meant to.

Which law binds the cantonal institution. The federal law governs health care in the whole Federation (čl. 1), and
čl. 66 names directors of institutions whose founder is a canton (st. 4) or a municipality (st. 5); st. 11–12 apply to
every health institution. Health is a competence shared by the Federation and the cantons (FBiH Constitution čl. III.2
tač. b). No clause of čl. 41 or 42 defers to federal law on the number of mandates: čl. 41 st. 1 'imenuje se na temelju
javnoga oglasa sukladno zakonu' concerns the public announcement. The federal čl. 66 has no proviso for cantonal law.
`yields` stays unset on both; no constitutional priority clause is encoded (`outranks` unset), as in MH-588's BIH-0458
and BIH-0461.

Modelling choices.
* Situation: a health institution in Županija Posavska (so in the Federation); its director's mandate has expired; the
  number of consecutive mandates the same person has completed as director of the same institution; whether the
  re-appointment follows a public announcement; whether the person meets cantonal čl. 42 st. 1 (VII degree, five years'
  experience). Conduct: whether the same person is appointed again.
* Cantonal čl. 42 st. 2 (7/26 text) is a permission. Federal čl. 66 st. 12's 'ali najviše za još jedan mandatni period'
  is read as a prohibition of a further appointment of a person who has completed two mandates (the first and 'još
  jedan'); counted as consecutive mandates in the same institution, the narrowest reading.
* The federal director's qualifications (čl. 66 st. 6) differ from the cantonal ones (čl. 42 st. 1); that difference is
  not the claim, and the federal bar of st. 12 does not depend on them.
* Two legal orders, neither yields: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih0462

open BihLaw

/-- A vacancy for the director of a health institution in Županija Posavska, and its former director. -/
structure Vacancy where
  /-- The institution is a health institution in Županija Posavska (cantonal law čl. 1), hence in the Federation
  (federal law čl. 1). -/
  institutionInPosavina : Bool
  /-- The former director's mandate has expired ('Po isteku mandata'). -/
  mandateExpired : Bool
  /-- The appointment follows a public announcement ('na temelju javnoga oglasa'). -/
  publicAnnouncement : Bool
  /-- The former director meets cantonal čl. 42 st. 1 (VII degree and five years' experience). -/
  qualified : Bool
  /-- The consecutive mandates the same person has completed as director of the same institution. -/
  mandatesCompleted : Nat
  deriving Repr

/-- What the board does. -/
structure Appointment where
  /-- The same person is appointed director again. -/
  reappointed : Bool
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def federalSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Cantonal čl. 42 st. 2 (text of 7/26, from 13 June 2026): "Po isteku mandata ista osoba može, na temelju javnoga
oglasa, ponovno biti imenovana za ravnatelja u istoj zdravstvenoj ustanovi.", with st. 1 ("Za ravnatelja zdravstvene
ustanove može se imenovati osoba koja ima najmanje VII. stupanj stručne spreme … i pet godina radnog iskustva u
struci.").

Conditions encoded: an institution of the Županija, the mandate expired, a public announcement, the person qualified
under st. 1. Allowed: the same person appointed again. -/
def cantonalPermission : Norm Vacancy Appointment :=
  { source := cantonSrc "čl. 42 st. 2"
    scope := fun v => v.institutionInPosavina = true ∧ v.mandateExpired = true ∧ v.publicAnnouncement = true ∧
      v.qualified = true
    deontic := .permission fun _ a => a.reappointed = true }

/-- Federal čl. 66 st. 12: "Po isteku mandata isto lice može, na osnovu javnog oglasa, ponovo biti imenovano za
direktora u istoj zdravstvenoj ustanovi, ali najviše za još jedan mandatni period." (a contrario: no further
appointment after the second mandate), with st. 11 ("Mandat direktora traje četiri godine.").

Conditions encoded: a health institution in the Federation, the mandate expired, two consecutive mandates completed in
the same institution. Compliant: the same person is not appointed again. -/
def federalLimit : Norm Vacancy Appointment :=
  { source := federalSrc "čl. 66 st. 12"
    scope := fun v => v.institutionInPosavina = true ∧ v.mandateExpired = true ∧ 2 ≤ v.mandatesCompleted
    deontic := .duty fun _ a => a.reappointed = false }

/-- Cantonal čl. 42 st. 2 as 1/13 čl. 4 wrote it (until 12 June 2026): "… ponovno biti imenovana za ravnatelja u istoj
zdravstvenoj ustanovi, ali najviše za još jedno mandatno razdoblje." The limit read into the permission's scope. -/
def cantonalPermission2013 : Norm Vacancy Appointment :=
  { source := cantonSrc "čl. 42 st. 2 (1/13)"
    scope := fun v => v.institutionInPosavina = true ∧ v.mandateExpired = true ∧ v.publicAnnouncement = true ∧
      v.qualified = true ∧ v.mandatesCompleted < 2
    deontic := .permission fun _ a => a.reappointed = true }

/-- Witness: a director who has completed two consecutive mandates, re-appointment after a public announcement. -/
def witness : Vacancy :=
  { institutionInPosavina := true, mandateExpired := true, publicAnnouncement := true, qualified := true,
    mandatesCompleted := 2 }

theorem collide_of (v : Vacancy) (hi : v.institutionInPosavina = true) (hm : v.mandateExpired = true)
    (hp : v.publicAnnouncement = true) (hq : v.qualified = true) (hn : 2 ≤ v.mandatesCompleted) :
    Collide cantonalPermission federalLimit v :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hi, hm, hp, hq⟩, Norm.applies_of_no_exceptions rfl ⟨hi, hm, hn⟩,
    ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩⟩

theorem collide : Collide cantonalPermission federalLimit witness := collide_of witness rfl rfl rfl rfl (by decide)

/-- The witness in words: in the autumn of 2026 the second consecutive four-year mandate of the director of a health
institution in Županija Posavska expires. The director is a doctor with more than five years' experience. After a
public announcement the board appoints the same person again, for a third mandate. Cantonal čl. 42 st. 2, as 7/26 left it, allows the
re-appointment of the same person after the mandate expires with no limit; federal čl. 66 st. 12 allows it 'at most for
one more mandate', so it forbids the third. The norms are of two legal orders and neither yields, so no reconciling rule
decides. -/
theorem conflict : GenuineConflict cantonalPermission federalLimit :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a first re-appointment (one mandate completed) is allowed by both texts; nothing collides. -/
theorem no_collision_second_mandate (v : Vacancy) (h : v.mandatesCompleted < 2) :
    ¬ Collide cantonalPermission federalLimit v := by
  intro ⟨_, ⟨⟨_, _, hn⟩, _⟩, _⟩
  omega

/-- Control: the cantonal text before 7/26 (1/13 čl. 4) carried the same limit; it never collided with the federal
one. -/
theorem no_collision_before_7_26 (v : Vacancy) : ¬ Collide cantonalPermission2013 federalLimit v := by
  intro ⟨⟨⟨_, _, _, _, h1⟩, _⟩, ⟨⟨_, _, h2⟩, _⟩, _⟩
  omega

end BihLaw.Findings.Bih0462
