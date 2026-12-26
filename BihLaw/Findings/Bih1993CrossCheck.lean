import BihLaw.Defects

/-!
# BIH-1993, cross-check (MH-1775)

Written from the claim and the corpus text, before the first formalization was opened.

* FBiH Zakon o zaštiti na radu (79/20) čl. 62 st. 1: 'Izvještaj o povredi na radu koja se dogodi i profesionalnom
  oboljenju koje nastane na radnom mjestu, poslodavac je dužan dostaviti radniku koji je pretrpio povredu, odnosno kod
  kojeg je nastalo oboljenje, nadležnom zavodu zdravstvenog osiguranja …, ovlaštenoj zdravstvenoj ustanovi …, kao i
  nadležnoj inspekciji rada, u roku od sedam dana od dana pretrpljene povrede odnosno nastanka oboljenja.'
* St. 2: 'Izvještaj iz stava (1) ovog člana podnosi se na obrascu čiji sadržaj i način podnošenja propisuje federalni
  ministar u saradnji sa federalnim ministrom zdravstva.'
* Pravilnik 9/23 čl. 5 st. 1: 'Izvještaj o profesionalnom oboljenju sadrži sljedeće podatke: … f) nalaz i mišljenje
  zdravstvene ustanove koja je utvrdila postojanje profesionalnog oboljenja.' Čl. 4 st. 1 tač. h asks the same of an
  injury report: 'nalaz i mišljenje doktora u zdravstvenoj ustanovi gdje je povrijeđeni pregledan'. Čl. 7: what the
  employer delivers is the 'izvještaj u koji su upisani svi podaci propisani ovim pravilnikom'.

**Reading.** 'Nastanak oboljenja' is the day the disease arose, not the day it was established. The same paragraph speaks
of the disease 'koje nastane na radnom mjestu' and the worker 'kod kojeg je nastalo oboljenje'; the rulebook (čl. 6 st. 2)
and the Zakon o zdravstvenom osiguranju (čl. 28 st. 3: 'utvrđivanja oboljenja od profesionalne bolesti') say 'utvrditi'
when they mean the other day. An occupational disease comes from a longer influence of the work (Zakon o PIO čl. 50:
'prouzrokovane dužim neposrednim uticajem procesa rada'), so the two days as a rule differ.
-/

namespace BihLaw.Findings.Bih1993CrossCheck

open BihLaw

inductive Event where
  /-- 'povreda na radu koja se dogodi' -/
  | injury
  /-- 'profesionalno oboljenje koje nastane' -/
  | disease
  deriving DecidableEq, Repr

/-- One event at work. Days are numbered from 1 January of one year. -/
structure Case where
  event : Event
  /-- the person liable is the worker's employer ('poslodavac', čl. 3 st. 1 tač. a) -/
  byEmployer : Bool
  /-- 'na radnom mjestu' -/
  atWorkplace : Bool
  /-- the worker is a police officer or soldier and the rules of that service are contrary to this law (čl. 6 st. 2) -/
  contraryServiceRules : Bool
  /-- the day the injury was suffered or the disease arose -/
  occurredOn : Nat
  /-- the day the health institution examined the injured worker, or established the occupational disease; `none` while it
  has not. Its finding exists from that day only. -/
  findingOn : Option Nat
  deriving DecidableEq, Repr

/-- What the employer does. -/
structure Conduct where
  /-- the day the paper is delivered, if it is -/
  deliveredOn : Option Nat
  /-- to the worker, the health insurance fund, the occupational medicine institution and the labour inspection -/
  toAllFour : Bool
  /-- on the prescribed form, with every item but the finding -/
  onForm : Bool
  /-- the day the health institution's finding was entered in it, if it was -/
  findingEnteredOn : Option Nat
  deriving DecidableEq, Repr

def art62 : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu"
    gazette := "Službene novine Federacije BiH 79/20", article := "čl. 62 st. 1" }

/-- The paper delivered on day `d` is the report of st. 2: on the form, with the finding of the health institution (rulebook
čl. 5 st. 1 tač. f; čl. 4 st. 1 tač. h), which can be entered only once it exists and must be there at delivery (čl. 7). -/
def IsReport (s : Case) (c : Conduct) (d : Nat) : Prop :=
  c.onForm = true ∧ ∃ e f, s.findingOn = some e ∧ c.findingEnteredOn = some f ∧ e ≤ f ∧ f ≤ d

/-- čl. 6 st. 2: the law does not apply to soldiers and police officers where contrary to the rules on their service. -/
def serviceRules : Exception Case :=
  { source := { art62 with article := "čl. 6 st. 2" }, holds := fun s => s.contraryServiceRules = true }

/-- Čl. 62 st. 1 with a time limit that starts on `start s`. Conditions: the employer; an injury or an occupational disease
at the workplace. The article has no condition that the disease is established or that the employer knows of it. -/
def reportWithin7From (start : Case → Nat) : Norm Case Conduct :=
  { source := art62
    enacted := 20201107
    scope := fun s => s.byEmployer = true ∧ s.atWorkplace = true
    exceptions := [serviceRules]
    deontic := .duty fun s c =>
      ∃ d, c.deliveredOn = some d ∧ c.toAllFour = true ∧ IsReport s c d ∧ s.occurredOn ≤ d ∧ d ≤ start s + 7 }

/-- The article as written: 'od dana pretrpljene povrede odnosno nastanka oboljenja'. -/
def report : Norm Case Conduct := reportWithin7From (·.occurredOn)

/-- Whenever the finding comes later than the seventh day, no conduct complies. -/
theorem unmeetable_of_late {s : Case} {e : Nat} (he : s.findingOn = some e) (hl : s.occurredOn + 7 < e) :
    report.deontic.Unmeetable s := by
  rintro c ⟨d, _, _, ⟨_, e', f, he', _, hef, hfd⟩, _, hd⟩
  rw [he] at he'
  cases he'
  have hd' : d ≤ s.occurredOn + 7 := hd
  omega

/-- A worker's hearing loss from noise arises on 15 March (day 74); the institution establishes it as an occupational
disease on 10 June (day 161). -/
def witness : Case := ⟨.disease, true, true, false, 74, some 161⟩

theorem governs : report.applies witness :=
  ⟨⟨rfl, rfl⟩, by intro e he; cases List.mem_singleton.1 he; simp [serviceRules, witness]⟩

/-- Witness: the time limit ended on 22 March, the finding that the report must contain exists from 10 June. -/
theorem defect : ImpossibleDuty report :=
  ⟨witness, governs, unmeetable_of_late (e := 161) rfl (by decide)⟩

/-! ## Controls -/

/-- The duty can be met whenever the finding comes within the seven days, as it usually does for an injury. -/
theorem meetable_of_timely {s : Case} {e : Nat} (he : s.findingOn = some e) (h1 : s.occurredOn ≤ e)
    (h2 : e ≤ s.occurredOn + 7) : ¬ report.deontic.Unmeetable s :=
  fun h => h ⟨some e, true, true, some e⟩
    ⟨e, rfl, rfl, ⟨rfl, e, e, he, rfl, Nat.le_refl _, Nat.le_refl _⟩, h1, h2⟩

/-- Were the time to run from the day the disease is established, the duty could be met in every case with a finding: the
defect rests on the reading of 'nastanak' above. -/
theorem meetable_from_finding {s : Case} {e : Nat} (he : s.findingOn = some e) (h1 : s.occurredOn ≤ e) :
    ¬ (reportWithin7From fun s => s.findingOn.getD s.occurredOn).deontic.Unmeetable s :=
  fun h => h ⟨some e, true, true, some e⟩
    ⟨e, rfl, rfl, ⟨rfl, e, e, he, rfl, Nat.le_refl _, Nat.le_refl _⟩, h1, by simp [he]⟩

end BihLaw.Findings.Bih1993CrossCheck
