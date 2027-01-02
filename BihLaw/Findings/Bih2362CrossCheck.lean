import BihLaw.Defeasible

/-!
# BIH-2362, cross-check (MH-2181)

Second formalization, written from the claim and the law in `corpus/` without reading `BihLaw.Findings.Bih2362` or the finding's explanation
(`docs/method/cross-check.md`).

* Who: a judge or prosecutor against whom disciplinary proceedings run (čl. 68). Čl. 4 st. 5 includes court presidents, chief prosecutors and
  members of the Council in these words.
* When: čl. 68 'u toku trajanja disciplinskog postupka'. Čl. 67 st. 1 starts the proceedings with the filing of the charge ('tužba'), after the
  investigation. Čl. 71 st. 1 has no limit in time; čl. 70 st. 1, on confidentiality before the charge, has one.
* What: čl. 68 item a) the allegations of the offence and the evidence pointing to them, from whatever source; čl. 71 st. 1 a complaint or letter received
  by the Office of the Disciplinary Prosecutor and the information collected during the investigation, for everyone but the Council. The
  disciplinary commissions are part of the Council (čl. 63 st. 1: 'Vijeće, uključujući i njegove disciplinske komisije').
* So the conditions cross: evidence that first comes up before the commission (čl. 63 st. 1) is under čl. 68 alone; a complaint before the charge,
  or a third person's wish to see it, is under čl. 71 alone. Both are provisions of one act, with no clause on priority.
* Conduct: whether the item is made known to the person. 'Na propisan način' is the way of the Council's Poslovnik (čl. 86: the charge is served
  'zajedno sa svim priloženim dokumentima'; čl. 113f st. 1: the parties may see the file). It settles how the judge is told, not whether.
* The readings in which nothing remains of the conflict are controls below. No words of the law choose between them and the literal reading.
-/

namespace BihLaw.Findings.Bih2362CrossCheck

open BihLaw

/-- Where the matter stands. -/
inductive Stage where
  /-- complaint or investigation; no charge filed -/
  | beforeCharge
  /-- the charge is filed and the proceedings run (čl. 67 st. 1) -/
  | proceedings
  /-- the proceedings are over -/
  | ended
  deriving DecidableEq

/-- Where the item of information comes from. -/
inductive Item where
  /-- a complaint or letter alleging a breach of duty, received by the Office -/
  | complaint
  /-- information collected during the investigation -/
  | investigation
  /-- the charge itself -/
  | charge
  /-- evidence first obtained by or presented to the commission (čl. 63 st. 1) -/
  | commissionEvidence
  deriving DecidableEq

/-- Who would learn of the item. -/
inductive Person where
  /-- the judge or prosecutor the allegations are about -/
  | concerned
  /-- the Council, its commissions included -/
  | council
  /-- anyone else -/
  | other
  deriving DecidableEq

/-- One item of information and one person who may be told of it. -/
structure Case where
  /-- the allegations are against a judge or prosecutor in the sense of čl. 4 st. 5 -/
  againstJudge : Bool
  stage : Stage
  item : Item
  /-- the item states the allegations of the offence charged, or is evidence pointing to them -/
  bearsOnCharge : Bool
  person : Person
  /-- the Council has asked for the item -/
  councilAsked : Bool

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article := article }

/-- Čl. 68 item a): "U toku trajanja disciplinskog postupka, sudija ili tužilac protiv kojeg se vodi postupak ima sljedeća prava koja moraju biti
garantirana …: (a) pravo da na propisan način bude upoznat s navodima o disciplinskom prekršaju i dokazima koji ukazuju na te navode". The
conduct is whether the item is made known to the person. -/
def informJudge : Norm Case Bool :=
  { source := law "čl. 68 tač. a, čl. 67 st. 1, čl. 4 st. 5"
    scope := fun c => c.againstJudge = true ∧ c.stage = .proceedings ∧ c.bearsOnCharge = true ∧ c.person = .concerned
    deontic := .duty fun _ madeKnown => madeKnown = true }

/-- Čl. 71 st. 1: "Pritužba ili dopis koji zaprimi Ured disciplinskog tužioca u kojem se navode povrede dužnosti od strane sudija ili tužilaca, kao i
informacije prikupljene tokom istrage predstavljaju tajnu, izuzev za Vijeće, po njegovom zahtjevu." The Council is an exception. -/
def keepSecret : Norm Case Bool :=
  { source := law "čl. 71 st. 1, čl. 4 st. 5"
    scope := fun c => c.againstJudge = true ∧ (c.item = .complaint ∨ c.item = .investigation)
    exceptions := [⟨law "čl. 71 st. 1", fun c => c.person = .council ∧ c.councilAsked = true⟩]
    deontic := .duty fun _ madeKnown => madeKnown = false }

/-- A document the Office collected in the investigation and on which the charge rests; the proceedings run; the judge charged. -/
def witness : Case := ⟨true, .proceedings, .investigation, true, .concerned, false⟩

theorem inform_applies : informJudge.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩

theorem secret_applies : keepSecret.applies witness :=
  ⟨⟨rfl, Or.inr rfl⟩, fun e he h => by
    cases List.mem_singleton.1 he
    exact nomatch h.1⟩

theorem collide : Collide informJudge keepSecret witness := by
  refine ⟨inform_applies, secret_applies, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c = true := h1
  have h2' : c = false := h2
  rw [h1'] at h2'
  exact nomatch h2'

/-- Evidence first presented to the commission: čl. 68 alone. -/
theorem inform_not_narrower : ¬ MoreSpecific informJudge keepSecret :=
  not_moreSpecific_of (t := ⟨true, .proceedings, .commissionEvidence, true, .concerned, false⟩)
    ⟨rfl, rfl, rfl, rfl⟩ (fun h => h.2.elim (fun h => nomatch h) (fun h => nomatch h))

/-- A complaint before the charge: čl. 71 alone. -/
theorem secret_not_narrower : ¬ MoreSpecific keepSecret informJudge :=
  not_moreSpecific_of (t := ⟨true, .beforeCharge, .complaint, true, .other, false⟩)
    ⟨rfl, Or.inl rfl⟩ (fun h => nomatch h.2.1)

/-- The judge charged must be told of the evidence against them (čl. 68 item a)), and the same evidence, collected in the investigation, is secret for
everyone but the Council (čl. 71 st. 1). The judge is not the Council, and čl. 71 does not end its secrecy with the charge. The conditions cross and no clause of
the act orders the two. -/
theorem conflict : GenuineConflict informJudge keepSecret :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl inform_not_narrower secret_not_narrower
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls: other readings -/

/-- Čl. 68 item a) compared only for what the Office received or collected, the items čl. 71 speaks of. -/
def informOfFile : Norm Case Bool :=
  { informJudge with scope := fun c => informJudge.scope c ∧ (c.item = .complaint ∨ c.item = .investigation) }

/-- So compared, the right of the one judge during the proceedings is narrower than the secrecy for everyone at any time, and prevails. -/
theorem settled_if_compared_by_file : Settled informOfFile keepSecret :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.2⟩, ⟨true, .beforeCharge, .complaint, true, .other, false⟩, ⟨rfl, Or.inl rfl⟩, fun h => nomatch h.1.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 71 with the judge's right in the proceedings read into it as an exception. -/
def secretButForJudge : Norm Case Bool :=
  { keepSecret with exceptions := ⟨law "čl. 68 tač. a", informJudge.scope⟩ :: keepSecret.exceptions }

theorem no_conflict_if_right_is_exception : ¬ GenuineConflict informJudge secretButForJudge :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_cons_self _ _, h.1.1.1⟩) h

/-- Čl. 71 read with the limit in time of čl. 70 st. 1: secrecy until the charge. -/
def secretUntilCharge : Norm Case Bool :=
  { keepSecret with scope := fun c => keepSecret.scope c ∧ c.stage = .beforeCharge }

theorem no_conflict_if_until_charge : ¬ GenuineConflict informJudge secretUntilCharge := by
  intro ⟨s, h, _⟩
  have h1 : s.stage = .proceedings := h.1.1.2.1
  have h2 : s.stage = .beforeCharge := h.2.1.1.2
  rw [h1] at h2
  exact nomatch h2

/-! ## Controls: cases without a collision -/

/-- Before the charge čl. 68 gives no right yet. -/
theorem no_collision_before_charge (c : Case) (h : c.stage = .beforeCharge) : ¬ Collide informJudge keepSecret c := by
  intro hc
  have h1 : c.stage = .proceedings := hc.1.1.2.1
  rw [h] at h1
  exact nomatch h1

/-- The charge itself is no complaint received and no information collected: telling the judge of it keeps both articles. -/
theorem no_collision_on_charge (c : Case) (h : c.item = .charge) : ¬ Collide informJudge keepSecret c := by
  intro hc
  have h1 := hc.2.1.1.2
  rw [h] at h1
  exact h1.elim (fun h => nomatch h) (fun h => nomatch h)

/-- Nothing collides for third persons: čl. 68 item a) is the right of the judge charged alone. -/
theorem no_collision_for_others (c : Case) (h : c.person ≠ .concerned) : ¬ Collide informJudge keepSecret c :=
  fun hc => h hc.1.1.2.2.2

end BihLaw.Findings.Bih2362CrossCheck
