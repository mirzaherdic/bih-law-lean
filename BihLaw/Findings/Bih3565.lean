import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3565: negligent breach of guard duty with a grave injury or a death: up to three or five years (čl. 246d st. 5 tač. c, d) vs three months to five years (st. 6)

Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15,
40/15, 35/18, 46/21, 31/23, 47/23; 37/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-2450.

The law: 'Vojno lice koje postupi protivno propisima o stražarskoj, čuvarskoj, patrolnoj ili drugoj sličnoj službi, i time prouzrokuje teške posljedice za službu
ili službu teško ugrozi …' (čl. 246d st. 1; st. 2: the same near a depot or another important object); 'Ako je krivičnim djelom iz st. (1) i (2) ovog člana neko lice teško
tjelesno povrijeđeno ili je prouzrokovana imovinska šteta velikih razmjera ili su nastupile druge teške posljedice …' (st. 3); '… neko lice usmrćeno …' (st. 4).
'Vojno lice koje počini krivično djelo iz st. (1) do (4) ovog člana iz nehata, kaznit će se: … c) za krivično djelo iz stava (3) ovog člana, kaznom zatvora do tri
godine; d) za krivično djelo iz stava (4) ovog člana, kaznom zatvora do pet godina.' (st. 5). 'Ako je krivičnim djelom iz stava (5) ovog člana prouzrokovana posljedica iz st. (3)
ili (4) ovog člana, počinilac će se kazniti kaznom zatvora od tri mjeseca do pet godina.' (st. 6).

Modelling choices.
* What is compared. St. 6 takes every offence of st. 5 with a result of st. 3 or 4. Tač. c) and d) are exactly the negligent offences with these results. Compared as the two
  points together, the conditions are the same and nothing orders them: the reading taken, because it alone leaves both rules a case.
  Point by point, each of c) and d) is narrower than st. 6 and would prevail (`settled_c_alone`, `settled_d_alone`); then st. 6 would have no case at all (`nothing_left_for_paragraph6`).
  St. 5 as a whole is wider than st. 6, which would prevail (`settled_whole_paragraph5`); then c) and d) would have none (`nothing_left_for_c_and_d`). *Lex specialis* so points both ways, by the
  unit chosen, and each way strikes out words of the law.
* Another reading: c) and d) for a deliberate breach with a result brought about by negligence, st. 6 where the breach itself was negligent. The article makes no such
  difference ('počini krivično djelo … iz nehata' has one meaning for all four points), but on it nothing collides: `no_collision_if_split_by_fault`.
* One offence, one article: no question of several offences (čl. 53).
* 'Teške posljedice za službu ili službu teško ugrozi' is for the court to decide: an open term. Every rule compared takes it over from st. 1. The injury of the witness is a
  medical fact; 'druge teške posljedice' (st. 3) are not needed for it.
* Mitigation (čl. 49, 50) lowers a floor and never lifts a ceiling: the main witness is above the ceiling of tač. c). `conflict_death` rests on a floor and supposes no mitigating circumstances.
* Wartime (čl. 246p) is left out of the situation.
* Conduct: the punishment determined for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 48 st. 1: 'Sud će
  učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one band is the permission to choose within
  it, the other the duty to stay within it. As two duties only, overlapping bands would not collide. Prison runs from 30 days to 20 years (čl. 42 st. 1),
  written as 1 to 240 months.
-/

namespace BihLaw.Findings.Bih3565

/-- Conduct: the prison sentence determined for the act, in months. -/
structure Punishment where
  months : Nat
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …', in months. -/
def prison (lo hi : Nat) (p : Punishment) : Prop := lo ≤ p.months ∧ p.months ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- What came of the breach. -/
inductive Outcome where
  | none
  /-- St. 3: a grave bodily injury, damage of large extent or other grave consequences. -/
  | grave
  /-- St. 4: a person was killed. -/
  | death
  deriving DecidableEq, Repr

/-- A soldier on guard, watch, patrol or similar duty, in peacetime. -/
structure Case where
  /-- 'Vojno lice' (čl. 1 st. 11). -/
  soldier : Bool
  /-- Acts against the regulations on that duty. -/
  breach : Bool
  /-- The breach was deliberate; if not, it was negligent (čl. 36). -/
  deliberate : Bool
  outcome : Outcome
  deriving DecidableEq, Repr

/-- The effect on the service that st. 1 (and so st. 2 to 6) requires. -/
def graveForService : OpenTerm Case :=
  { term := "prouzrokuje teške posljedice za službu ili službu teško ugrozi"
    source := kzSource "čl. 246d st. 1"
    decidedBy := "the court trying the case"
    why := "the law does not say when consequences for the service, or a danger to it, are grave" }

/-- The offence of st. 1 or 2 committed by negligence (st. 5). -/
def NegligentBreach (s : Case) : Prop :=
  s.soldier = true ∧ s.breach = true ∧ s.deliberate = false ∧ graveForService.Holds s

/-- The bands of st. 5: a) up to six months (st. 1; b, for st. 2, up to one year, is not told apart: it has no part in the comparison), c) up to three years, d) up to five. -/
def band5 : Outcome → Punishment → Prop
  | .none => prison 1 6
  | .grave => prison 1 36
  | .death => prison 1 60

/-- St. 5 tač. c) and d) together, quoted above: the negligent offence with a result of st. 3 or 4. The court must stay within the band. -/
def pointsCD : Norm Case Punishment :=
  { source := kzSource "čl. 246d st. 5 tač. c, d"
    scope := fun s => NegligentBreach s ∧ s.outcome ≠ .none
    deontic := .duty fun s p => band5 s.outcome p }

/-- St. 6, quoted above: an offence of st. 5 that brought about a result of st. 3 or 4. The court may impose any sentence of the band. -/
def paragraph6 : Norm Case Punishment :=
  { source := kzSource "čl. 246d st. 6"
    scope := fun s => NegligentBreach s ∧ s.outcome ≠ .none
    deontic := .permission fun _ p => prison 3 60 p }

/-- Witness: a sentry carelessly leaves the gate open, a stranger walks in, and someone is gravely injured. -/
def witness : Case := { soldier := true, breach := true, deliberate := false, outcome := .grave }

/-- The same, and someone is killed. -/
def fatal : Case := { witness with outcome := .death }

/-- The same, and nobody is hurt. -/
def harmless : Case := { witness with outcome := .none }

theorem scope_witness (h : graveForService.Holds witness) : NegligentBreach witness ∧ witness.outcome ≠ .none :=
  ⟨⟨rfl, rfl, rfl, h⟩, by decide⟩

theorem scope_fatal (h : graveForService.Holds fatal) : NegligentBreach fatal ∧ fatal.outcome ≠ .none :=
  ⟨⟨rfl, rfl, rfl, h⟩, by decide⟩

/-- The witness in words: a sentry's careless breach endangers the service gravely, and someone is gravely injured by it. That is the offence of st. 3 committed by negligence (st. 5 tač. c), and
an offence of st. 5 that brought about a result of st. 3 (st. 6). Four years are within the band of st. 6 and above the ceiling of tač. c), three years. -/
theorem conflict (h : Determined [graveForService] witness) : GenuineConflict paragraph6 pointsCD :=
  have hs := scope_witness (h _ (List.mem_singleton.2 rfl))
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hs, ⟨48⟩, ⟨by decide, by decide⟩, fun hb => absurd hb.2 (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The death -/

/-- St. 5 tač. c) and d) as what the court may impose. -/
def pointsCDPermit : Norm Case Punishment := { pointsCD with deontic := .permission fun s p => band5 s.outcome p }

/-- St. 6 as the bounds the court must keep. -/
def paragraph6Bounds : Norm Case Punishment := { paragraph6 with deontic := .duty fun _ p => prison 3 60 p }

/-- After a death the ceilings are the same, but two months are allowed by tač. d) and below the floor of st. 6. -/
theorem conflict_death (h : Determined [graveForService] fatal) : GenuineConflict pointsCDPermit paragraph6Bounds :=
  have hs := scope_fatal (h _ (List.mem_singleton.2 rfl))
  ⟨fatal,
    ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hs, ⟨2⟩, ⟨by decide, by decide⟩, fun hb => absurd hb.1 (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other units of comparison -/

/-- St. 5 tač. c) alone. -/
def pointC : Norm Case Punishment :=
  { source := kzSource "čl. 246d st. 5 tač. c"
    scope := fun s => NegligentBreach s ∧ s.outcome = .grave
    deontic := .duty fun _ p => prison 1 36 p }

/-- St. 5 tač. d) alone. -/
def pointD : Norm Case Punishment :=
  { source := kzSource "čl. 246d st. 5 tač. d"
    scope := fun s => NegligentBreach s ∧ s.outcome = .death
    deontic := .duty fun _ p => prison 1 60 p }

/-- St. 5 as a whole, with or without a result. -/
def paragraph5 : Norm Case Punishment :=
  { source := kzSource "čl. 246d st. 5"
    scope := NegligentBreach
    deontic := .duty fun s p => band5 s.outcome p }

/-- Taken alone, tač. c) is narrower than st. 6 and would prevail. -/
theorem settled_c_alone (h : graveForService.Holds fatal) : Settled pointC paragraph6 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ hs => ⟨hs.1, fun e => Outcome.noConfusion (hs.2.symm.trans e)⟩, fatal, scope_fatal h, fun hs => Outcome.noConfusion hs.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So would tač. d). -/
theorem settled_d_alone (h : graveForService.Holds witness) : Settled pointD paragraph6 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ hs => ⟨hs.1, fun e => Outcome.noConfusion (hs.2.symm.trans e)⟩, witness, scope_witness h, fun hs => Outcome.noConfusion hs.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- But then st. 6 has no case left: whatever falls under it falls under tač. c) or d). -/
theorem nothing_left_for_paragraph6 (s : Case) (h : paragraph6.scope s) : pointC.scope s ∨ pointD.scope s := by
  obtain ⟨hb, ho⟩ := h
  cases e : s.outcome with
  | none => exact absurd e ho
  | grave => exact Or.inl ⟨hb, e⟩
  | death => exact Or.inr ⟨hb, e⟩

/-- Against st. 5 as a whole, st. 6 is the narrower and would prevail. -/
theorem settled_whole_paragraph5 (h : graveForService.Holds harmless) : Settled paragraph6 paragraph5 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ hs => hs.1, harmless, ⟨rfl, rfl, rfl, h⟩, fun hs => hs.2 rfl⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- But then tač. c) and d) have no case left: whatever falls under them falls under st. 6. -/
theorem nothing_left_for_c_and_d (s : Case) (h : pointC.scope s ∨ pointD.scope s) : paragraph6.scope s := by
  cases h with
  | inl h => exact ⟨h.1, fun e => Outcome.noConfusion (h.2.symm.trans e)⟩
  | inr h => exact ⟨h.1, fun e => Outcome.noConfusion (h.2.symm.trans e)⟩

/-! ## The reading not taken -/

/-- Tač. c) and d) read as the deliberate breach whose result was brought about by negligence. -/
def pointsCDDeliberate : Norm Case Punishment :=
  { pointsCD with scope := fun s => s.soldier = true ∧ s.breach = true ∧ s.deliberate = true ∧ graveForService.Holds s ∧ s.outcome ≠ .none }

theorem no_collision_if_split_by_fault (s : Case) : ¬ Collide paragraph6 pointsCDDeliberate s :=
  fun hc => Bool.noConfusion (hc.1.1.1.2.2.1.symm.trans hc.2.1.1.2.2.1)

end BihLaw.Findings.Bih3565
