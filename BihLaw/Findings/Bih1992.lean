import BihLaw.Defects

/-!
# BIH-1992: the trade union must publish the agreement on the jobs that may not be interrupted by the day it announces the strike, and the employer proposed none (FBiH Zakon o štrajku čl. 5 st. 8): no impossible duty

Formalized in MH-1438. Zakon o štrajku (Službene novine Federacije BiH 14/00). **Rejected.**

* Čl. 5 st. 1: 'Na prijedlog poslodavca, sindikat i poslodavac sporazumno utvrđuju poslove koji se ne mogu prekidati za vrijeme štrajka.'
* Čl. 5 st. 4: 'Ako sindikat i poslodavac ne postignu sporazum iz stava 1. ovog člana u roku od pet dana, od dana početka sporazumjevanja, rješavanje
  nastalog spora povjerava se arbitraži.'
* Čl. 5 st. 8: 'Najkasnije na dan najave štrajka, sindikat je dužan objaviti sporazum o poslovima na kojima se rad ne može prekidati za vrijeme štrajka.'
* Čl. 1 st. 2: strikes in the Army, the police, the administration 'uredit će se posebnim zakonom'.

**The reading.** St. 8 governs a union that has an agreement on the day of the announcement; it does not order the union to have one.
1. The duty is to publish ('objaviti'), and its object is the agreement st. 1 describes. St. 1 makes that agreement depend on a proposal of the
   employer, so the article itself provides for strikes without one.
2. Where the law makes a step a condition of the strike it says so: 'Štrajk ne može započeti prije okončanja postupka mirenja' (čl. 6 st. 1). It says
   nothing of the kind about the agreement, and čl. 4 st. 2 does not list it among the contents of the announcement.
3. Čl. 13 tač. 2 fines the union that 'ne objavi sporazum', not one that made none.
4. Read without the presupposition, an employer could keep any strike from being lawfully announced by staying silent, although čl. 2 st. 1 gives the
   union the right to call it and čl. 5 st. 3 does not let even the agreement 'onemogućiti ili ograničiti pravo na štrajk'.

For a warning strike of up to two hours only st. 8 applies (čl. 2 st. 3). It then governs an agreement that exists already, for example one in a
collective agreement (st. 9); that st. 1 does not apply there is a further sign that st. 8 does not order an agreement to be made.

**What the rejection rests on.** The text has no 'ako'. Without the presupposition the duty would be impossible where the employer is silent
(`impossible_if_unconditional`). It would be impossible too for an agreement made only after the announcement, were such an agreement within st. 8
(`impossible_if_later_agreements_count`); a duty due at the latest on the day of the announcement is read as concerning an agreement that exists by then.
-/

namespace BihLaw.Findings.Bih1992

open BihLaw

/-- A trade union that announces a strike. Days are counted from any common start. -/
structure Situation where
  announcedOn : Nat
  /-- the day the agreement on the jobs that may not be interrupted was made; `none`: there is none -/
  agreedOn : Option Nat
  /-- a strike čl. 1 st. 2 leaves to a separate law -/
  separateLaw : Bool
  deriving Repr

/-- An agreement exists on day `d`. -/
def Situation.AgreementBy (s : Situation) (d : Nat) : Prop := ∃ a, s.agreedOn = some a ∧ a ≤ d

/-- Čl. 5 st. 8 (quoted above) with the part of its scope that is in question left open as `presupposed`.

Conditions encoded: a strike under this law (čl. 1 st. 2) and `presupposed`. Conduct: the day of publication. Compliant: no later than the day of the
announcement (st. 8), and an agreement exists on that day, since only then can one be published (st. 1: it is made by both, on the employer's proposal). -/
def publish (presupposed : Situation → Prop) : Norm Situation Nat :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o štrajku",
        gazette := "Službene novine Federacije BiH 14/00", article := "čl. 5 st. 8" }
    enacted := 20000502
    scope := fun s => s.separateLaw = false ∧ presupposed s
    deontic := .duty fun s day => day ≤ s.announcedOn ∧ s.AgreementBy day }

/-- Čl. 5 st. 8 as read here: it governs where an agreement exists by the day of the announcement. -/
def duty : Norm Situation Nat := publish fun s => s.AgreementBy s.announcedOn

/-- The rejection: wherever the duty governs, the union can publish the agreement on the day of the announcement; it needs nobody's help for that. -/
theorem not_defect : ¬ ImpossibleDuty duty :=
  not_impossibleDuty_of_meetable (n := duty) rfl fun s h => ⟨s.announcedOn, Nat.le_refl _, h.1.2⟩

/-- The duty is not empty: a union with an agreement of day 3 announces a strike on day 5. -/
theorem governs : duty.applies ⟨5, some 3, false⟩ :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, 3, rfl, by decide⟩

/-- The candidate's situation: the employer proposed nothing, so there is no agreement. The duty does not govern it. -/
theorem silent_employer_not_governed (day : Nat) : ¬ duty.applies ⟨day, none, false⟩ :=
  fun h => let ⟨_, ha, _⟩ := h.1.2; nomatch ha

/-- The reading **not** taken, that of the candidate: st. 8 governs every announced strike. Then a union whose employer is silent cannot comply. -/
theorem impossible_if_unconditional : ImpossibleDuty (publish fun _ => True) :=
  (impossibleDuty_iff (n := publish fun _ => True) rfl).2
    ⟨⟨0, none, false⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, trivial⟩, fun _ hc => let ⟨_, ha, _⟩ := hc.2; nomatch ha⟩

/-- A second reading **not** taken: st. 8 governs whenever an agreement is made, also after the announcement. Then an agreement of day 4 cannot be
published by the announcement of day 0. -/
theorem impossible_if_later_agreements_count : ImpossibleDuty (publish fun s => s.agreedOn.isSome = true) := by
  refine (impossibleDuty_iff (n := publish fun s => s.agreedOn.isSome = true) rfl).2
    ⟨⟨0, some 4, false⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, fun day hc => ?_⟩
  obtain ⟨h1, a, ha, h2⟩ := hc
  have h1 : day ≤ 0 := h1
  have : 4 = a := Option.some.inj ha
  omega

end BihLaw.Findings.Bih1992
