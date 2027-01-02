import BihLaw.Defeasible

/-!
# BIH-4433: pay compensation of a mother whose child dies near the end of the maternity leave, Kanton 10

* ZR: Kanton 10, Zakon o radu (Narodne novine Hercegbosanske županije 10/22), čl. 66: 'Ako žena rodi mrtvo dijete ili ako dijete umre prije isteka porodiljnog dopusta, ima pravo produljiti
  porodiljni dopust za onoliko vremena koliko je, prema nalazu ovlaštenog liječnika, potrebno …, a najmanje 45 dana od porođaja, odnosno od smrti djeteta, za koje vrijeme joj pripadaju sva prava
  po osnovi porodiljnog dopusta.' Čl. 68 st. 1: 'Za vrijeme korištenja porodiljnog dopusta radnik ima pravo na naknadu plaće, sukladno posebnom zakonu.' The leave itself lasts a year (čl. 62 st. 1).
* OD: Kanton 10, Odluka o pravu na naknadu umjesto plaće ženi-majci … (1/13, 6/15, 10/26), točka IV st. 1: 'Pravo na naknadu umjesto plaće korisnik prava ostvaruje sve dok koristi porodiljni
  dopust, a najduže jednu godinu.'

**Readings taken.** No words decide any of them.

* 'Najduže jednu godinu' covers every leave, the extended one too: the sentence speaks of the whole time she uses the leave, and OD has no rule on the loss of a child
  (`no_collision_if_ordinary_leave_only`).
* 'Sva prava po osnovi porodiljnog dopusta' takes in the compensation of čl. 68 st. 1, and 'sukladno posebnom zakonu' does not let a decision, which is no law, end it while the leave lasts
  (`settled_if_decision_counts`).
* The compensation is the one the institute pays from the canton's budget (OD točka V); ZR čl. 68 st. 2 speaks only of a difference the employer may add (`no_collision_if_other_payer`).

**Priority.** One legal order, a law and a bylaw: the law is the higher one (`law_higher`), which does not settle the pair.
-/

namespace BihLaw.Findings.Bih4433

open BihLaw

/-- An employed mother with the right to the compensation (OD točka II), who lost the child and uses all the leave she is entitled to. Days are counted from the first day of the leave. -/
structure Loss where
  /-- the child was stillborn -/
  stillborn : Bool
  /-- the day of the stillbirth or of the child's death -/
  lossDay : Nat
  /-- the day on which the leave would have run out without the loss, at most 365 (ZR čl. 62 st. 1) -/
  leaveEnd : Nat
  /-- days from that day which she needs to recover, by the finding of the authorised doctor -/
  neededDays : Nat
  /-- she is a director (ZR čl. 27 st. 4) -/
  director : Bool
  /-- her pay is regulated by one of the canton's laws on pay in the public service -/
  cantonalPayLaw : Bool

/-- The days of leave, from its first day, for which compensation is paid. -/
structure Payment where
  instituteDays : Nat
  otherDays : Nat

def labourLaw (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu", gazette := "Narodne novine Hercegbosanske županije 10/22", article }

def decision (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .bylaw
    act := "Odluka o pravu na naknadu umjesto plaće ženi-majci, za vrijeme odsutnosti s posla radi trudnoće, porođaja i njege djeteta"
    gazette := "Narodne novine Hercegbosanske županije 1/13, 6/15, 10/26", article }

def payLaw : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o plaćama i naknadama korisnika Proračuna Hercegbosanske županije"
    gazette := "Narodne novine Hercegbosanske županije 8/22, 9/22, 1/24", article := "čl. 32" }

/-- `paid` days reach the end of the extended leave: as long as the doctor finds necessary, and 45 days at least, from the loss. -/
def CoversExtension (s : Loss) (paid : Nat) : Prop := s.lossDay + s.neededDays ≤ paid ∧ s.lossDay + 45 ≤ paid

/-- ZR čl. 66 with čl. 68 st. 1 (quoted above). Conditions: a stillbirth, or the child's death before the leave runs out. Compliant: compensation from the institute to the end of the extension.
Exceptions: čl. 27 st. 4 ('Na ravnatelja se ne primjenjuju odredbe Glave IV-VII. i XI. ovoga zakona'), and the canton's pay laws, which give their employees the compensation 'prema propisima
kojima se uređuje ova oblast u Županiji' (čl. 32). -/
def extension : Norm Loss Payment :=
  { source := labourLaw "čl. 66, čl. 68 st. 1"
    enacted := 20220921
    scope := fun s => s.leaveEnd ≤ 365 ∧ (s.stillborn = true ∨ s.lossDay < s.leaveEnd)
    exceptions :=
      [ { source := labourLaw "čl. 27 st. 4", holds := fun s => s.director = true },
        { source := payLaw, holds := fun s => s.cantonalPayLaw = true } ]
    deontic := .duty fun s p => CoversExtension s p.instituteDays }

/-- OD točka IV st. 1 (quoted above), for whoever has the right: no day after the first year is paid. -/
def oneYear : Norm Loss Payment :=
  { source := decision "čl. IV st. 1"
    enacted := 20130114
    scope := fun _ => True
    deontic := .duty fun _ p => p.instituteDays ≤ 365 }

theorem extension_applies {s : Loss} (h : extension.scope s) (hd : s.director = false) (hp : s.cantonalPayLaw = false) : extension.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [extension, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with he | he <;> subst he <;> simp_all

theorem unsettled : ¬ Settled extension oneYear ∧ ¬ Settled oneYear extension :=
  unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)

/-- The two collide exactly where the extension goes past the first year. -/
theorem collide_iff (s : Loss) (h : extension.scope s) (hd : s.director = false) (hp : s.cantonalPayLaw = false) :
    Collide extension oneYear s ↔ 365 < s.lossDay + max s.neededDays 45 := by
  constructor
  · intro hc
    apply Nat.lt_of_not_le
    intro hle
    refine hc.2.2 ⟨365, 0⟩ ⟨⟨?_, ?_⟩, Nat.le_refl _⟩
    · show s.lossDay + s.neededDays ≤ 365
      omega
    · show s.lossDay + 45 ≤ 365
      omega
  · intro hl
    refine ⟨extension_applies h hd hp, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
    intro p ⟨⟨h1, h2⟩, h3⟩
    have h3 : p.instituteDays ≤ 365 := h3
    omega

/-- A saleswoman in Livno began the leave on 5 January 2026; the child dies on 20 December, 349 days later. The doctor finds nothing beyond the 45 days necessary. -/
def witness : Loss :=
  { stillborn := false, lossDay := 349, leaveEnd := 365, neededDays := 45, director := false, cantonalPayLaw := false }

/-- The labour law extends her leave to 3 February 2027 with all its rights, the compensation among them; the decision ends the compensation after one year. -/
theorem conflict : GenuineConflict extension oneYear :=
  ⟨witness, (collide_iff witness ⟨by decide, Or.inr (by decide)⟩ rfl rfl).2 (by decide), unsettled⟩

/-- The law is the higher norm: it is the one to apply. That does not settle the pair. -/
theorem law_higher : PrevailsBy .superior extension oneYear :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-! ## Other readings and controls -/

/-- OD točka IV st. 1 if the one year limited only the ordinary leave, so that the extension of ZR čl. 66 stood outside it. -/
def oneYearOrdinaryLeave : Norm Loss Payment :=
  { oneYear with exceptions := [{ source := labourLaw "čl. 66", holds := extension.scope }] }

theorem no_collision_if_ordinary_leave_only (s : Loss) : ¬ Collide extension oneYearOrdinaryLeave s :=
  fun ⟨ha, hb, _⟩ => hb.2 _ (List.mem_singleton.2 rfl) ha.1

/-- If 'sukladno posebnom zakonu' let the decision say for how long the leave is paid, the labour law would give way to it and the pair would be settled. -/
theorem settled_if_decision_counts :
    Settled oneYear { extension with yields := fun src => src = oneYear.source } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Rank.noConfusion hp.2.1
  | posterior => exact Rank.noConfusion hp.2.1
  | superior => exact hp.2 rfl
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- If another payer (the employer) could owe the compensation for the days after the year, both acts could be kept. -/
theorem no_collision_if_other_payer (s : Loss) :
    ¬ Collide { extension with deontic := .duty fun s p => CoversExtension s (p.instituteDays + p.otherDays) } oneYear s := by
  intro ⟨_, _, hc⟩
  refine hc ⟨0, s.lossDay + s.neededDays + 45⟩ ⟨⟨?_, ?_⟩, Nat.zero_le _⟩
  · show s.lossDay + s.neededDays ≤ 0 + (s.lossDay + s.neededDays + 45)
    omega
  · show s.lossDay + 45 ≤ 0 + (s.lossDay + s.neededDays + 45)
    omega

end BihLaw.Findings.Bih4433
