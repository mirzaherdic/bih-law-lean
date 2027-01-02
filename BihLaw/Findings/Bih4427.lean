import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-4427: unemployment benefit in Kanton 10 claimed late without a justified reason: no right (K10 law 1/13 čl. 32 st. 1) vs the benefit from the day of the claim (FBiH law čl. 33 st. 5)

Formalized in MH-3761.

**The cantonal law**: Zakon o posredovanju pri upošljavanju i socijalnoj sigurnosti neuposlenih osoba Hercegbosanske županije (Narodne novine Hercegbosanske županije 1/13).
* Čl. 32 st. 1: 'Pravo na novčanu naknadu stječe neuposlena osoba ako se prijavi i podnese zahtjev u roku od 30 dana od dana prestanka radnog odnosa, odnosno dana odjave obrta ili djelatnosti.'
* St. 2: whoever misses it 'iz opravdanih razloga' may claim within 30 days of the end of the reason; st. 3: the reason is 'privremena spriječenost za rad'. St. 4: the benefit runs from the first day after the employment 'ako podnese
  zahtjev … u roku iz st. 1. i 2. ovog članka'. Nothing is said of a claim later than that.

**The federal law**: Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba (Službene novine Federacije BiH 41/01, 22/05, 9/08; unofficial consolidation).
* Čl. 33 st. 1 to 4: the same four paragraphs. St. 5: 'Ako nezaposlena osoba podnese zahtjev nakon roka iz st. 1. i 2. ovog člana novčana naknada joj pripada od dana podnošenja zahtjeva pa do isteka vremena za koje bi joj pripadalo pravo
  na novčanu naknadu.' St. 6: nothing for a claim 'poslije isteka vremena za koje bi joj pripadalo pravo'.
* It speaks to the cantonal services itself: čl. 32 st. 1 and 35 st. 1 (the service of the person's residence decides), čl. 8 st. 4 f).

Reading taken: 'stječe … ako' in the cantonal st. 1 is a condition of the right, so a later claim is refused. St. 2 supports it: an extra time limit for the sick would be of little use if everybody could claim later. The other reading, on which
the cantonal law is silent on late claims, is `no_collision_if_silent`. The federal st. 1 has the same words, and there st. 5 shows they are not the last word.

What does not decide it. Two legal orders, so neither the later (2013) nor a special rule decides. Social policy belongs to the Federation and the cantons together (Ustav FBiH čl. III.2 e), and čl. III.3 gives both the right to make policy
without saying whose rule prevails. Federal čl. 1 st. 1 ('poštujući nadležnosti kantona i njihove različitosti') describes the law's subject and is no clause that it gives way. Cantonal čl. 54 ends in the canton the application of 'drugih
propisa i odluka iz oblasti upošljavanja'; a canton's law cannot end a federal one by that, and the framework gives such a clause effect only within one legal order.

Conduct: the decision on the claim. Days are counted from the end of the employment (or the closing of the trade).
-/

namespace BihLaw.Findings.Bih4427

open BihLaw BihLaw.Patterns

/-- A person who claims the benefit from the employment service of Kanton 10. -/
structure Claim where
  /-- unemployed under both laws (čl. 3 of each) -/
  unemployed : Bool
  /-- eight months at work, without a break or within the last 18 (cantonal čl. 27 st. 1, federal čl. 29 st. 1) -/
  eightMonths : Bool
  /-- contributed knowingly to the loss of the job, or left without a justified reason (cantonal čl. 35, federal čl. 36) -/
  atFault : Bool
  /-- resident in the canton (cantonal čl. 31 st. 1, federal čl. 32 st. 1) -/
  residentInCanton : Bool
  /-- day of the claim -/
  claimDay : Qty .calendarDay
  /-- for a person who was temporarily unfit for work when the time ran out: the days from the end of that to the claim -/
  sinceUnfitness : Option (Qty .calendarDay)
  /-- last day of the time for which the benefit would be due (cantonal čl. 29, federal čl. 30 st. 2) -/
  lastDay : Qty .calendarDay
  deriving Repr

/-- The decision on the claim. -/
inductive Decision where
  | refuse
  /-- the benefit from one day to another, both included -/
  | grant (first last : Qty .calendarDay)
  deriving Repr, DecidableEq

def canton (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o posredovanju pri upošljavanju i socijalnoj sigurnosti neuposlenih osoba Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 1/13", article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba",
    gazette := "Službene novine Federacije BiH 41/01, 22/05, 9/08", article }

/-- The other conditions of the benefit, the same in both laws. -/
def Entitled (c : Claim) : Prop :=
  c.unemployed = true ∧ c.eightMonths = true ∧ c.atFault = false ∧ c.residentInCanton = true

/-- Within the 30 days of st. 1, or of st. 2 for a person who was unfit for work (st. 3). -/
def InTime (c : Claim) : Prop :=
  c.claimDay ≤ days 30 ∨ ∃ d, c.sinceUnfitness = some d ∧ d ≤ days 30

/-- Cantonal čl. 32 st. 1 with st. 2 and 3, quoted above. Conditions: a claim by a person who meets the other conditions, after both time limits. Compliant: the claim is refused. -/
def lateRefused : Norm Claim Decision :=
  { source := canton "čl. 32 st. 1", enacted := 20130122
    scope := fun c => Entitled c ∧ ¬ InTime c
    deontic := .duty fun _ d => d = .refuse }

/-- Federal čl. 33 st. 5 with st. 6, quoted above. Conditions: the same late claim, made before the time of the benefit has run out. Compliant: the benefit from the day of the claim to the end of that time. -/
def latePaid : Norm Claim Decision :=
  { source := federal "čl. 33 st. 5"
    scope := fun c => Entitled c ∧ ¬ InTime c ∧ c.claimDay ≤ c.lastDay
    deontic := .duty fun c d => d = .grant c.claimDay c.lastDay }

/-- Employment ended on 1 March after six years at work, so six months of benefit, to 1 September (184 days). Never unfit for work; the claim is made on 15 May, day 75. -/
def worker : Claim :=
  { unemployed := true, eightMonths := true, atFault := false, residentInCanton := true,
    claimDay := days 75, sinceUnfitness := none, lastDay := days 184 }

theorem worker_late : ¬ InTime worker := by
  rintro (h | ⟨_, h, _⟩)
  · exact absurd h (by decide)
  · cases h

theorem collide : Collide lateRefused latePaid worker :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, worker_late⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl⟩, worker_late, by decide⟩,
    fun _ h => Decision.noConfusion (h.1.symm.trans h.2)⟩

/-- The witness in words: a worker with six years at work loses the job on 1 March, is well, and claims on 15 May. The cantonal law gives the right only on a claim within 30 days, so the claim is refused; the federal law gives the benefit from
15 May to 1 September. One decision is made and it cannot do both. Two legal orders, and neither law gives way to the other. -/
theorem conflict : GenuineConflict lateRefused latePaid :=
  ⟨worker, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- They collide for every late claim made before the time of the benefit has run out. -/
theorem collide_every_late_claim (c : Claim) (h : latePaid.scope c) : Collide lateRefused latePaid c :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1⟩, Norm.applies_of_no_exceptions rfl h,
    fun _ hd => Decision.noConfusion (hd.1.symm.trans hd.2)⟩

/-! ## Controls -/

/-- The other reading of the cantonal article: it only says what a claim in time brings (st. 4, the benefit from the first day), and is silent on later ones. -/
def timelyPaid : Norm Claim Decision :=
  { lateRefused with
    source := canton "čl. 32 st. 1, 4"
    scope := fun c => Entitled c ∧ InTime c
    deontic := .duty fun c d => d = .grant (days 1) c.lastDay }

/-- On that reading nothing collides: the federal st. 5 fills the silence. -/
theorem no_collision_if_silent : ¬ GenuineConflict timelyPaid latePaid :=
  not_genuine_of_no_collide fun _ h => h.2.1.1.2.1 h.1.1.2

/-- A claim after the time of the benefit has run out is refused under both laws (federal st. 6): the federal st. 5 does not reach it. -/
theorem no_collision_after_last_day (c : Claim) (h : c.lastDay < c.claimDay) : ¬ Collide lateRefused latePaid c :=
  fun hc => Nat.not_le_of_lt h hc.2.1.1.2.2

end BihLaw.Findings.Bih4427
