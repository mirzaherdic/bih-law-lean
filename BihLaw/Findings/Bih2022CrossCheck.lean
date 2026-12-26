import BihLaw.Defects

/-!
# BIH-2022, second formalization (MH-1786): the injury report due in seven days and the inspector's opinion in it

Written without sight of the first module, from the claim in MH-1786 and the texts in `corpus/`: Zakon o zaštiti na radu
(Službene novine Federacije BiH 79/20) čl. 3, 5, 6, 61–63, 74–79; the rulebook on the injury report (9/23), whole. The form itself
(Obrazac 1) is not in the corpus.

**The duty**: law čl. 62 st. 1: "Izvještaj o povredi na radu koja se dogodi i profesionalnom oboljenju koje nastane na radnom mjestu,
poslodavac je dužan dostaviti radniku koji je pretrpio povredu, odnosno kod kojeg je nastalo oboljenje, nadležnom zavodu zdravstvenog
osiguranja …, ovlaštenoj zdravstvenoj ustanovi …, kao i nadležnoj inspekciji rada, u roku od sedam dana od dana pretrpljene povrede
odnosno nastanka oboljenja."

**What the report is**: law čl. 62 st. 2: "Izvještaj iz stava (1) ovog člana podnosi se na obrascu čiji sadržaj i način podnošenja propisuje
federalni ministar". Rulebook čl. 4 st. 1: "Izvještaj o povredi na radu sadrži sljedeće podatke: … g) mišljenje inspektora rada, odnosno
zaštite na radu iz člana 6. stav (5) ovog pravilnika i h) nalaz i mišljenje doktora". Čl. 6 st. 5: the employer sends the form, once
the doctor has filled it in, to the inspection "radi unošenja mišljenja inspektora rada … u slučajevima teške povrede na radu, kolektivne
povrede i smrtnih slučajeva". Čl. 7: "Izvještaj u koji su upisani svi podaci propisani ovim pravilnikom poslodavac je dužan odmah, bez
odlaganja, dostaviti" to the same four recipients.

**No time limit for the inspector.** Čl. 6 gives the employer three days (st. 2) and the doctor two (st. 4); st. 5 gives the inspector
none. Law čl. 79 st. 2 and 4 oblige the inspector to investigate ('izvršiti uviđaj') and set no time either.

**Readings.**

* *The report of čl. 62 st. 1 is the one with all data entered* (st. 2 with rulebook čl. 4 and 7). On the reading not taken, a report
  without the opinion satisfies the law and the opinion follows later; then the duty can be met (`meetable_without_opinion`). Against it: the
  law leaves the content to the form, and rulebook čl. 7 knows one delivery to these recipients, of the complete report.
* *The opinion is needed only in the three cases of čl. 6 st. 5*, though čl. 4 st. 1 g) stands in the list for every report: point g)
  itself refers to čl. 6 st. 5. This is the reading that asks less of the employer.
* *A severe injury* ('teška povreda') is for a body to determine; no proof here uses it: the witness is a death and not marked severe.
  (Written blind as an `OpenTerm`; made a field after the comparison, because no theorem rests on its determination.)
* *Delivery to the injured worker* is not asked where the worker has died, so that this alone cannot make the duty impossible.
-/

namespace BihLaw.Findings.Bih2022CrossCheck

def lawArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu"
    gazette := "Službene novine Federacije BiH 79/20", article }

def rulebookArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o sadržaju i načinu podnošenja izvještaja o povredi na radu i profesionalnom oboljenju"
    gazette := "Službene novine Federacije BiH 9/23", article }

inductive Event where
  /-- 'povreda na radu' -/
  | injury
  /-- 'profesionalno oboljenje' -/
  | disease
  deriving DecidableEq

/-- An event at an employer's, and when the others whose entries the report needs make them. Days are calendar days counted
from the day of the injury or the onset of the disease (day 0). -/
structure Case where
  event : Event
  /-- it happened, or arose, 'na radnom mjestu' -/
  atWorkplace : Bool
  /-- the person is a 'radnik' of the employer (law čl. 3 st. 1 b) -/
  worker : Bool
  /-- a member of the armed forces or the police -/
  forcesOrPolice : Bool
  /-- the rules on service in the armed forces or the police are contrary to this duty (law čl. 6 st. 2) -/
  contraryServiceRules : Bool
  /-- 'teška povreda na radu', as the doctor or the inspector determines it; neither act defines it, and `false` in every witness here -/
  severe : Bool
  /-- 'smrtni slučaj' -/
  fatal : Bool
  /-- 'kolektivna povreda' -/
  collective : Bool
  /-- first day on which the doctor's (or health institution's) finding is in the form -/
  doctorDay : Nat
  /-- first day on which the inspector's opinion is in the form, whatever the employer does; `none`: never -/
  opinionDay : Option Nat

/-- Rulebook čl. 6 st. 5: the inspector's opinion is entered for a severe or collective injury and a death; čl. 5 asks for none in the
report on a disease. -/
def NeedsOpinion (s : Case) : Prop :=
  s.event = .injury ∧ (s.severe = true ∨ s.collective = true ∨ s.fatal = true)

/-- The four recipients of law čl. 62 st. 1 and rulebook čl. 7. -/
inductive Recipient where
  | worker
  | insuranceInstitute
  | occupationalMedicine
  | inspection
  deriving DecidableEq

/-- A copy is due to each, to the worker only while alive. -/
def Due (s : Case) (r : Recipient) : Prop := r = .worker → s.fatal = false

/-- What the employer does: the day of its own entries, and the day it delivers the report to each recipient. -/
structure Handling where
  ownEntries : Nat
  delivery : Recipient → Option Nat

/-- On day `d` the form holds all data but the inspector's opinion. -/
def OtherData (s : Case) (c : Handling) (d : Nat) : Prop := c.ownEntries ≤ d ∧ s.doctorDay ≤ d

/-- On day `d` the inspector's opinion is in the form. -/
def OpinionEntered (s : Case) (d : Nat) : Prop := ∃ o, s.opinionDay = some o ∧ o ≤ d

/-- A report 'u koji su upisani svi podaci' (rulebook čl. 7): it can be delivered on day `d` only if it exists by then. -/
def Complete (s : Case) (c : Handling) (d : Nat) : Prop :=
  OtherData s c d ∧ (NeedsOpinion s → OpinionEntered s d)

/-- Law čl. 62 st. 1 with st. 2 and rulebook čl. 4, 6 and 7: the complete report to every recipient by the seventh day. -/
def report : Norm Case Handling :=
  { source := lawArt "čl. 62 st. 1"
    enacted := 20201107
    scope := fun s => s.atWorkplace = true ∧ s.worker = true
    exceptions :=
      [{ source := lawArt "čl. 6 st. 2"
         holds := fun s => s.forcesOrPolice = true ∧ s.contraryServiceRules = true }]
    deontic := .duty fun s c => ∀ r, Due s r → ∃ d, c.delivery r = some d ∧ d ≤ 7 ∧ Complete s c d }

/-- The whole class of the claim: the duty governs the case, the opinion is needed, and it is not there by the seventh day. -/
theorem impossibleAt_late_opinion (s : Case) (ha : report.applies s) (hn : NeedsOpinion s)
    (hl : ∀ o, s.opinionDay = some o → 7 < o) : ImpossibleDutyAt report s := by
  refine ⟨ha, ?_⟩
  intro c hc
  obtain ⟨d, _, hd, _, hop⟩ := hc .insuranceInstitute (fun h => Recipient.noConfusion h)
  obtain ⟨o, ho, hod⟩ := hop hn
  have := hl o ho
  omega

/-- The worker falls from a scaffold on 1 March (day 0) and dies that day; the doctor's finding is entered on the 3rd (day 2), the
inspector's opinion on the 10th (day 9). -/
def witness : Case := ⟨.injury, true, true, false, false, false, true, false, 2, some 9⟩

theorem witness_applies : report.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  cases List.mem_singleton.mp he
  exact fun h => Bool.false_ne_true h.1

/-- **Law čl. 62 st. 1 for a death at work on which the inspector gives an opinion on the ninth day.** The duty governs the case (a
worker, an injury at the workplace, no service rules); the report must hold the opinion, and by the seventh day it cannot. -/
theorem defect : ImpossibleDuty report :=
  ⟨witness, impossibleAt_late_opinion witness witness_applies ⟨rfl, Or.inr (Or.inr rfl)⟩
    (fun o h => by cases h; decide)⟩

/-! ## Controls -/

/-- A collective injury that all survive is a case too: the result does not turn on the death. -/
theorem defect_collective :
    ImpossibleDutyAt report ⟨.injury, true, true, false, false, false, false, true, 2, some 9⟩ :=
  impossibleAt_late_opinion _
    ⟨⟨rfl, rfl⟩, fun e he => by cases List.mem_singleton.mp he; exact fun h => Bool.false_ne_true h.1⟩
    ⟨rfl, Or.inr (Or.inl rfl)⟩ (fun o h => by cases h; decide)

/-- Where the doctor and, if needed, the inspector have written by the seventh day, the duty can be met. -/
theorem meetable_in_time (s : Case) (hd : s.doctorDay ≤ 7) (ho : NeedsOpinion s → OpinionEntered s 7) :
    ¬ ImpossibleDutyAt report s :=
  fun hi => hi.2 ⟨0, fun _ => some 7⟩ fun _ _ =>
    ⟨7, rfl, Nat.le_refl 7, ⟨Nat.zero_le 7, hd⟩, ho⟩

/-- The reading not taken: the report may go out without the opinion. -/
def withoutOpinion : Norm Case Handling :=
  { report with
    deontic := .duty fun s c => ∀ r, Due s r → ∃ d, c.delivery r = some d ∧ d ≤ 7 ∧ OtherData s c d }

/-- On that reading the witness's employer complies. -/
theorem meetable_without_opinion : ¬ ImpossibleDutyAt withoutOpinion witness :=
  fun hi => hi.2 ⟨0, fun _ => some 7⟩ fun _ _ =>
    ⟨7, rfl, Nat.le_refl 7, Nat.zero_le 7, by decide⟩

end BihLaw.Findings.Bih2022CrossCheck
