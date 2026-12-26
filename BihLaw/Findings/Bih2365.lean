import BihLaw.Defeasible

/-!
# BIH-2365: pay of a judge in Republika Srpska found guilty at first instance of a criminal offence: may be stopped by the disciplinary commission (Zakon o VSTV čl. 81 st. 1) vs reduced only as a consequence of disciplinary proceedings (Ustav Republike Srpske čl. 127 st. 1)

Formalized in MH-1783.

* Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine (Službeni glasnik BiH 25/04 to 50/24), čl. 81 st. 1: 'Ako je prvostepeni sud proglasio sudiju ili tužioca krivim za krivično djelo,
  Prvostepena disciplinska komisija može narediti da se obustavi isplata plaće i drugih naknada sudiji ili tužiocu do donošenja odluke drugostepenog suda po žalbi.' St. 2: 'Ako se u žalbenom
  postupku žalba usvoji, sudija ili tužilac ima pravo na isplatu bez odgađanja svih plaća i naknada čije su isplate obustavljene …'
* Ustav Republike Srpske, čl. 127 st. 1: 'Plata i druge naknade sudiji ne mogu biti umanjeni za vrijeme vršenja sudijske funkcije, osim kao posljedica disciplinskog postupka u skladu sa zakonom.'
* Čl. 138a st. 3, on the one reduction once allowed by a law: it may not be read so 'da je na bilo koji način ili u bilo kojem obliku, direktno ili indirektno, dozvoljeno neko drugo umanjenje plata i/ili drugih naknada sudiji zaštićenih članom 127. ovog
  Ustava'.

**No disciplinary proceedings.** Čl. 81 asks only for the conviction at first instance. That the commission which decides disciplinary cases gives the order does not make it their consequence: it finds no
disciplinary offence and imposes no measure of čl. 58 (which has its own cut, tač. c). The witness has no such proceedings.

**A stop is a reduction.** Conduct: what is paid for a month while the appeal is pending, and what stays owed. Two readings of 'umanjeni':
* the judge gets less in the month than is due (`conflict`, on which the finding rests); it fits the words 'na bilo koji način ili u bilo kojem obliku, direktno ili indirektno';
* the judge loses part of the right itself, a mere delay being none. A stop then reduces nothing if the appeal succeeds (`apart_if_delay_and_appeal_succeeds`), but where it fails st. 2 gives nothing back
  and the pay for those months is lost, so the norms still collide (`conflict_if_right_only`).

**The judge still performs the office.** Čl. 81 asks for no suspension; the witness is not suspended. A suspended judge might be said to be outside the constitutional rule.

**Priority.**
* Zakon o VSTV čl. 93: 'Zakoni ili zakonske odredbe sadržane u zakonima koji su na snazi u Republici Srpskoj, Federaciji Bosne i Hercegovine i Brčko Distriktu … moraju se uskladiti s ovim zakonom,
  a one odredbe koje nisu u skladu s ovim zakonom prestaju da važe.' It names laws and provisions in laws, not constitutions, so it does not end the entity's provision.
* The Constitution of BiH, čl. III st. 3 tač. b, has the entities comply with it 'kao i odluka institucija Bosne i Hercegovine'. If a state law is such a decision, that names the norm to apply; it
  does not remove the collision.
* Two legal orders, no clause by which one norm gives way to the other: `unsettled_of_order_ne`.
-/

namespace BihLaw.Findings.Bih2365

open BihLaw

/-- A month's pay of a judge in Republika Srpska. -/
structure PayCase where
  /-- a court of first instance found the judge guilty of a criminal offence and the appeal is pending (čl. 81 st. 1) -/
  convictedFirstInstance : Bool
  /-- the judge performs the office -/
  performing : Bool
  /-- the reduction is a consequence of disciplinary proceedings in accordance with the law -/
  disciplinary : Bool
  /-- the pay due for the month, in fening -/
  due : Nat
  /-- the appeal will succeed (čl. 81 st. 2) -/
  appealSucceeds : Bool
  deriving DecidableEq, Repr

structure Payment where
  /-- paid for the month, in fening -/
  paid : Nat
  /-- still to be paid once the appeal is decided, in fening -/
  owed : Nat
  deriving DecidableEq, Repr

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

def constitution (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05", article }

/-- Čl. 81 st. 1 with st. 2 (quoted above). Condition: guilty at first instance, appeal pending. Allowed: nothing is paid; the pay stays owed only if the appeal succeeds. -/
def mayStop : Norm PayCase Payment :=
  { source := stateLaw "čl. 81 st. 1"
    scope := fun p => p.convictedFirstInstance = true
    deontic := .permission fun p c => c.paid = 0 ∧ c.owed = if p.appealSucceeds then p.due else 0 }

/-- The constitutional rule (quoted above). Conditions: the judge performs the office; no disciplinary proceedings. Compliant: not less is paid than is due. -/
def notReduced : Norm PayCase Payment :=
  { source := constitution "čl. 127 st. 1"
    scope := fun p => p.performing = true ∧ p.disciplinary = false
    deontic := .duty fun p c => p.due ≤ c.paid }

/-- The same where only the loss of the right counts as a reduction. -/
def rightNotReduced : Norm PayCase Payment :=
  { notReduced with deontic := .duty fun p c => p.due ≤ c.paid + c.owed }

/-- A judge with pay of 4,000 KM a month, found guilty at first instance, not suspended, no disciplinary proceedings. -/
def convicted (succeeds : Bool) : PayCase :=
  { convictedFirstInstance := true, performing := true, disciplinary := false, due := 400000, appealSucceeds := succeeds }

/-- Witness: `convicted`, whatever the outcome of the appeal. The commission may have nothing paid; the Constitution has the whole pay paid. -/
theorem conflict_at (succeeds : Bool) : GenuineConflictAt mayStop notReduced (convicted succeeds) :=
  ⟨⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨⟨0, if succeeds then 400000 else 0⟩, ⟨rfl, rfl⟩, fun h => absurd (show 400000 ≤ 0 from h) (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

theorem conflict : GenuineConflict mayStop notReduced :=
  ⟨_, conflict_at true⟩

/-- On the reading that a delay is no reduction: the appeal fails and the pay is lost. -/
theorem conflict_if_right_only : GenuineConflict mayStop rightNotReduced :=
  ⟨convicted false, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      ⟨⟨0, 0⟩, ⟨rfl, rfl⟩, fun h => absurd (show 400000 ≤ 0 + 0 from h) (by decide)⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: on that reading nothing collides where the appeal succeeds. -/
theorem apart_if_delay_and_appeal_succeeds (p : PayCase) (h : p.appealSucceeds = true) : ¬ Collide mayStop rightNotReduced p := by
  intro ⟨_, _, c, ⟨h1, h2⟩, hn⟩
  apply hn
  show p.due ≤ c.paid + c.owed
  rw [h1, h2, if_pos h, Nat.zero_add]
  exact Nat.le_refl _

/-- Control: a cut that follows from disciplinary proceedings is outside the constitutional rule. -/
theorem apart_if_disciplinary (p : PayCase) (h : p.disciplinary = true) : ¬ Collide mayStop notReduced p :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

end BihLaw.Findings.Bih2365
