import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0798: a third mandate of the director of a health institution in the Županija Zapadnohercegovačka: allowed with no limit since 23/20 (ŽZH Zakon o zdravstvenoj zaštiti čl. 61 st. 8) vs 'ali najviše za još jedan mandatni period' (FBiH Zakon o zdravstvenoj zaštiti čl. 66 st. 12)

Canton: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22; the amending laws applied in `corpus/`, no official consolidation). Federation: Zakon o
zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13; čl. 66 is the text of 46/10). Formalized in MH-3122.

The cantonal text. 3/13 (in force 16 February 2013) had the federal sentence: '… ponovno biti imenovana za ravnatelja u istoj zdravstvenoj ustanovi, ali najviše za još jedno mandatno razdoblje.' 23/20 čl. 3 (in force
26 September 2020) deleted ', ali najviše za još jedno mandatno razdoblje'.

Do the two add up? A sentence that a person 'may be appointed again' can mean only that this text does not forbid it, and then the federal limit governs beside it (so BIH-0974, where no limit ever stood in the cantonal
sentence). Here the legislature struck the limit out of the very sentence, so the permission is read as taking in the third mandate. The other reading would leave the 2020 amendment without effect. An inference from the amendment,
not a clause: `no_collision_if_silent` is the other reading.

The federal rule.
* Čl. 66 st. 12 is read a contrario as a ban on appointing again a person who has completed two consecutive mandates in the same institution, the narrowest reading.
* Čl. 234 st. 3 and 4: until the municipality, canton or Federation takes over the founder's rights over an institution that existed in 2010, the earlier bodies exercise them, and the bodies of management and direction are appointed
  'u skladu s ovim zakonom' only 'Od dana preuzimanja'. Written as an exception of the federal rule, as in BIH-0973 and BIH-0974; the witness is an institution the Županija founded or took over.
* Čl. 66 names the directors of institutions founded by a canton (st. 4) or municipality (st. 5); st. 12 has no proviso for cantonal law. Cantonal čl. 61 st. 1 'sukladno zakonu' is about the public announcement.

Two legal orders and no clause: nothing settles the pair. No constitutional priority is encoded, as in BIH-0458.
-/

namespace BihLaw.Findings.Bih0798

/-- A director's post in a health institution in the Županija Zapadnohercegovačka, its mandate and the former director. -/
structure Vacancy where
  /-- 'Po isteku mandata'. -/
  mandateExpired : Bool
  /-- 'na temelju javnoga oglasa'. -/
  publicAnnouncement : Bool
  /-- The former director still meets the conditions for a director under both laws (cantonal čl. 61 st. 5, federal čl. 66 st. 6 and 9). -/
  qualified : Bool
  /-- Consecutive mandates the same person has completed as director of the same institution. -/
  mandatesCompleted : Nat
  /-- An institution of 2010 whose founder's rights have not been taken over yet (federal čl. 234 st. 3). -/
  rightsNotTakenOver : Bool
  deriving Repr

/-- Whether the board appoints the same person again. -/
structure Decision where
  reappointed : Bool
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/13, 21/17, 23/20, 19/22", article }

def federalSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Cantonal čl. 61 st. 8: 'Po isteku mandata ista osoba može, na temelju javnoga oglasa, ponovno biti imenovana za ravnatelja u istoj zdravstvenoj ustanovi.' -/
def cantonalPermission : Norm Vacancy Decision :=
  { source := cantonSrc "čl. 61 st. 8"
    enacted := 20200926
    scope := fun v => v.mandateExpired = true ∧ v.publicAnnouncement = true ∧ v.qualified = true
    deontic := .permission fun _ d => d.reappointed = true }

/-- Federal čl. 234 st. 4: 'Od dana preuzimanja osnivačkih prava nad zdravstvenim ustanovama … imenovaće organe upravljanja, rukovođenja i nadzora zdravstvene ustanove u skladu s ovim zakonom'. -/
def beforeTakeover : Exception Vacancy :=
  { source := federalSrc "čl. 234 st. 3-4", holds := fun v => v.rightsNotTakenOver = true }

/-- Federal čl. 66 st. 12: 'Po isteku mandata isto lice može, na osnovu javnog oglasa, ponovo biti imenovano za direktora u istoj zdravstvenoj ustanovi, ali najviše za još jedan mandatni period.' -/
def federalLimit : Norm Vacancy Decision :=
  { source := federalSrc "čl. 66 st. 12"
    enacted := 20100810
    scope := fun v => v.mandateExpired = true ∧ 2 ≤ v.mandatesCompleted
    exceptions := [beforeTakeover]
    deontic := .duty fun _ d => d.reappointed = false }

def witness : Vacancy :=
  { mandateExpired := true, publicAnnouncement := true, qualified := true, mandatesCompleted := 2, rightsNotTakenOver := false }

theorem federal_applies : federalLimit.applies witness :=
  ⟨⟨rfl, by decide⟩, by simp [federalLimit, beforeTakeover, witness]⟩

/-- The witness in words: in 2027 the second consecutive four-year mandate of the director of a dom zdravlja the Županija founded ends. The director is a doctor with the experience both laws ask for. After a public
announcement the board appoints the same person for a third mandate. Cantonal čl. 61 st. 8 allows it; federal čl. 66 st. 12 allows one more mandate at most. -/
theorem conflict : GenuineConflict cantonalPermission federalLimit :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, federal_applies, ⟨true⟩, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a second mandate is allowed by both laws. -/
theorem no_collision_second_mandate (v : Vacancy) (h : v.mandatesCompleted < 2) : ¬ Collide cantonalPermission federalLimit v := by
  intro ⟨_, ⟨⟨_, hn⟩, _⟩, _⟩
  omega

/-- Control: nothing collides while the founder's rights have not been taken over. -/
theorem no_collision_before_takeover (v : Vacancy) (h : v.rightsNotTakenOver = true) : ¬ Collide cantonalPermission federalLimit v :=
  not_collide_of_defeated_right ⟨beforeTakeover, List.mem_singleton.2 rfl, h⟩

/-- The cantonal sentence with the limit it had until 25 September 2020, which is also what it says now if the amendment left the number of mandates to the federal law. -/
def cantonalWithLimit : Norm Vacancy Decision :=
  { cantonalPermission with
    enacted := 20130216
    scope := fun v => (v.mandateExpired = true ∧ v.publicAnnouncement = true ∧ v.qualified = true) ∧ v.mandatesCompleted < 2 }

/-- Before 23/20, and now on the reading not taken, nothing collides. -/
theorem no_collision_if_silent (v : Vacancy) : ¬ Collide cantonalWithLimit federalLimit v := by
  intro ⟨⟨⟨_, h1⟩, _⟩, ⟨⟨_, h2⟩, _⟩, _⟩
  omega

end BihLaw.Findings.Bih0798
