import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3572: handing over a foreign minor for exploitation: at least five years (state Krivični zakon čl. 185 st. 2) vs at least ten (čl. 186 st. 2): settled

The Krivični zakon Bosne i Hercegovine (37/03 with the amending acts to 47/23 applied in corpus/; no official consolidated text). Formalized in MH-2452.

The ranges collide for someone who hands a 15-year-old foreign citizen over for forced labour (`collide`), but čl. 186 st. 2 is the special rule for that act (`settled`,
`no_conflict`).

Modelling choices.
* Which conditions to compare (`docs/method/conflicts.md`, "Two fine ranges for one act", also used for the KZ): alternatives that are different facts are compared one by one. Buying,
  selling, handing over, recruiting, transporting and hiding are different facts, so the one act both paragraphs name is compared: 'preda'.
* On that act every condition of čl. 185 st. 2 is met whenever those of čl. 186 st. 2 are: the victim is under 18, exploitation of any kind is one of its purposes ('odstranjivanja
  dijelova ljudskog tijela, iskorištavanja radom ili u druge protivpravne svrhe'), and handing a minor over for exploitation breaks 'pravila međunarodnog prava'. Čl. 186 adds the
  foreign state and leaves out other purposes (adoption). It is strictly narrower.
* That the breach of international law is always given there is an inference, not a clause. The European Convention čl. 4 forbids slavery, servitude and forced labour; the treaties on trafficking are not in
  corpus/. If the breach were a condition of its own, the conditions would cross: `conflict_if_breach_separate`.
* Compared whole, with all acts of both lists, they cross too: `conflict_if_compared_whole`. Not taken.
* The graver forms of čl. 186 (st. 3, 6) grade the offence of st. 2 and follow it; they are exceptions here. An adult offender; čl. 48 st. 1 binds the court to the range,
  čl. 50 st. 1 lowers the floors with mitigation.
-/

namespace BihLaw.Findings.Bih3572

/-- What is done with the minor. -/
inductive Act where
  /-- 'kupi' (čl. 185) -/
  | buy
  /-- 'proda' (čl. 185) -/
  | sell
  /-- 'preda drugome' (čl. 185), 'preda' (čl. 186) -/
  | handOver
  /-- 'posreduje u kupovini, prodaji ili predaji' (čl. 185) -/
  | mediate
  /-- 'vrbuje', 'navodi', 'preveze', 'sakrije' or 'primi' (čl. 186) -/
  | recruitMoveHideReceive
  deriving DecidableEq, Repr

/-- The acts of čl. 185 st. 2. -/
def Act.slaveTrade : Act → Bool
  | .recruitMoveHideReceive => false
  | _ => true

/-- The acts of čl. 186 st. 2. -/
def Act.trafficking : Act → Bool
  | .handOver | .recruitMoveHideReceive => true
  | _ => false

/-- What the act is done for. -/
inductive Purpose where
  /-- 'radi usvajanja' (čl. 185) -/
  | adoption
  /-- Labour, organs, sexual or other exploitation (čl. 186; in čl. 185 by name or as 'druge protivpravne svrhe'). -/
  | exploitation
  /-- Another unlawful purpose that exploits nobody (čl. 185). -/
  | otherUnlawful
  | lawful
  deriving DecidableEq, Repr

/-- One adult's act with a person. -/
structure Case where
  /-- The victim is under 18. -/
  minor : Bool
  /-- 'u državi u kojoj to lice nema prebivalište ili čiji nije državljanin' (čl. 186) -/
  foreignState : Bool
  act : Act
  purpose : Purpose
  /-- 'kršeći pravila međunarodnog prava' (čl. 185) -/
  breaksInternationalLaw : Bool
  /-- An official in the exercise of duty (čl. 186 st. 3). -/
  officialOnDuty : Bool
  /-- Graver harm to health, grievous injury or death (čl. 186 st. 6). -/
  graveHarm : Bool
  /-- The court finds particularly mitigating circumstances (čl. 49). -/
  mitigated : Bool
  deriving DecidableEq, Repr

/-- The sentence of prison, in months. -/
abbrev Sentence := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23",
    article }

/-- The range of čl. 185 st. 2: five to 20 years (čl. 42 st. 1); one year with mitigation (čl. 50 st. 1 tač. b). -/
def rangeSlavery (s : Case) (c : Sentence) : Prop := (if s.mitigated then 12 else 60) ≤ c ∧ c ≤ 240

/-- The range of čl. 186 st. 2: ten to 20 years; five with mitigation (čl. 50 st. 1 tač. a). -/
def rangeTrafficking (s : Case) (c : Sentence) : Prop := (if s.mitigated then 60 else 120) ≤ c ∧ c ≤ 240

/-- Čl. 185 st. 2: "Ko kršeći pravila međunarodnog prava kupi, proda, preda drugome ili posreduje u kupovini, prodaji ili predaji lica koja nisu navršila 18 godina života radi
usvajanja, odstranjivanja dijelova ljudskog tijela, iskorištavanja radom ili u druge protivpravne svrhe kaznit će se kaznom zatvora najmanje pet godina." All its conditions are
encoded. The court may fix any sentence in the range (čl. 48 st. 1). -/
def slavery : Norm Case Sentence :=
  { source := kzSource "čl. 185 st. 2"
    scope := fun s => s.breaksInternationalLaw = true ∧ s.act.slaveTrade = true ∧ s.minor = true ∧ s.purpose ≠ .lawful
    deontic := .permission rangeSlavery }

/-- Čl. 186 st. 2: "Ko vrbuje, navodi, preveze, preda, sakrije ili primi lice koje nije navršilo 18 godina života u svrhu iskorištavanja prostitucijom ili drugim oblikom
seksualnog iskorištavanja, prisilnim radom ili uslugama, ropstvom ili njemu sličnim odnosom, služenjem, odstranjivanjem dijelova ljudskog tijela ili u svrhu kakvog drugog
iskorištavanja u državi u kojoj to lice nema prebivalište ili čiji nije državljanin kaznit će se kaznom zatvora od najmanje deset godina." All its conditions are encoded. -/
def trafficking : Norm Case Sentence :=
  { source := kzSource "čl. 186 st. 2"
    scope := fun s => s.act.trafficking = true ∧ s.minor = true ∧ s.purpose = .exploitation ∧ s.foreignState = true
    exceptions :=
      [{ source := kzSource "čl. 186 st. 3", holds := fun s => s.officialOnDuty = true },
       { source := kzSource "čl. 186 st. 6", holds := fun s => s.graveHarm = true }]
    deontic := .duty rangeTrafficking }

/-- In BiH someone hands a 15-year-old foreign citizen over to another for forced labour. -/
def witness : Case :=
  { minor := true, foreignState := true, act := .handOver, purpose := .exploitation, breaksInternationalLaw := true, officialOnDuty := false,
    graveHarm := false, mitigated := false }

/-- Seven years are allowed by čl. 185 st. 2 and below the floor of čl. 186 st. 2. -/
theorem collide : Collide slavery trafficking witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl (by simp [slavery, witness, Act.slaveTrade]), ⟨by simp [trafficking, witness, Act.trafficking], ?_⟩,
    84, by simp [rangeSlavery, witness], by simp [rangeTrafficking, witness]⟩
  intro e he
  simp only [trafficking, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [witness]

/-! ## The act both paragraphs name: handing over -/

/-- A norm read on a part of its cases only: the situations `e` embeds. Source, conditions and content are the norm's own. -/
def onPart {S : Type} (e : S → Case) (n : Norm Case Sentence) : Norm S Sentence :=
  { source := n.source
    scope := fun s => n.scope (e s)
    exceptions := n.exceptions.map fun x => { source := x.source, holds := fun s => x.holds (e s) }
    deontic := match n.deontic with
      | .duty f => .duty fun s c => f (e s) c
      | .permission p => .permission fun s c => p (e s) c }

/-- Handing a person over to another. `otherBreach`: international law is broken for a reason other than exploitation. -/
structure HandingOver where
  minor : Bool
  foreignState : Bool
  purpose : Purpose
  otherBreach : Bool
  mitigated : Bool
  deriving DecidableEq, Repr

/-- Handing a person over for exploitation breaks international law (see the header: an inference). -/
def HandingOver.case (h : HandingOver) : Case :=
  { witness with minor := h.minor, foreignState := h.foreignState, purpose := h.purpose, mitigated := h.mitigated,
                 breaksInternationalLaw := decide (h.purpose = .exploitation) || h.otherBreach }

/-- For handing over, čl. 186 st. 2 is strictly narrower: čl. 185 st. 2 also has the minor handed over in their own state. -/
theorem settled : Settled (onPart HandingOver.case trafficking) (onPart HandingOver.case slavery) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t h
      have h : _ ∧ t.minor = true ∧ t.purpose = .exploitation ∧ t.foreignState = true := h
      simp [onPart, slavery, HandingOver.case, witness, Act.slaveTrade, h.2.1, h.2.2.1],
      ⟨true, false, .exploitation, false, false⟩, by simp [onPart, slavery, HandingOver.case, witness, Act.slaveTrade],
      by simp [onPart, trafficking, HandingOver.case]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the pair is no conflict: ten years or more for the foreign minor handed over for exploitation, five or more for the others. -/
theorem no_conflict : ¬ GenuineConflict (onPart HandingOver.case slavery) (onPart HandingOver.case trafficking) :=
  fun ⟨_, h⟩ => h.2.2 settled

/-! ## Readings not taken -/

/-- All acts of both lists compared at once: buying is only in čl. 185, recruiting only in čl. 186, and the conditions cross. -/
theorem conflict_if_compared_whole : GenuineConflict slavery trafficking :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { witness with act := .buy }) (by simp [slavery, witness, Act.slaveTrade]) (by simp [trafficking, Act.trafficking]))
      (not_moreSpecific_of (t := { witness with act := .recruitMoveHideReceive }) (by simp [trafficking, witness, Act.trafficking])
        (by simp [slavery, Act.slaveTrade]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Handing over, with the breach of international law as a fact of its own (`foreignState`, `breach`). -/
structure WithBreach where
  foreignState : Bool
  breach : Bool

def WithBreach.case (h : WithBreach) : Case := { witness with foreignState := h.foreignState, breaksInternationalLaw := h.breach }

/-- If a foreign minor could be handed over for exploitation without breaking international law, the conditions would cross. -/
theorem conflict_if_breach_separate : GenuineConflict (onPart WithBreach.case slavery) (onPart WithBreach.case trafficking) := by
  refine ⟨⟨true, true⟩, ⟨Norm.applies_of_no_exceptions rfl collide.1.1, ⟨collide.2.1.1, ?_⟩, collide.2.2⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨false, true⟩) (by simp [onPart, slavery, WithBreach.case, witness, Act.slaveTrade])
        (by simp [onPart, trafficking, WithBreach.case]))
      (not_moreSpecific_of (t := ⟨true, false⟩) (by simp [onPart, trafficking, WithBreach.case, witness, Act.trafficking])
        (by simp [onPart, slavery, WithBreach.case]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  intro x hx
  obtain ⟨y, hy, rfl⟩ := List.mem_map.1 hx
  exact collide.2.1.2 y hy

/-! ## Were they two offences

Čl. 53 st. 1: 'Ako je počinilac jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za
svako od tih krivičnih djela'. -/

/-- A sentence fixed for one of two offences: `first` tells whether it is the one for čl. 185 st. 2. -/
structure Fixing where
  first : Bool
  sentence : Sentence

/-- The band of čl. 185 st. 2, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := slavery.source, scope := slavery.scope
    deontic := .permission fun s f => f.first = true ∧ rangeSlavery s f.sentence }

/-- The band of čl. 186 st. 2, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := trafficking.source, scope := trafficking.scope
    deontic := .duty fun s f => f.first = false → rangeTrafficking s f.sentence }

/-- On the reading not taken (two offences) nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3572
