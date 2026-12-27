import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3577: drugs or weapons carried over the customs line past customs control: one to ten years (state Krivični zakon čl. 214 st. 3) vs at least three (čl. 195 st. 1, čl. 193 st. 1)

The Krivični zakon Bosne i Hercegovine (37/03 with the amending acts to 47/23 applied in corpus/; no official consolidated text). Formalized in MH-2452.

Čl. 195 and 193 have their floor of three years from 8/10; čl. 214 is still as 37/03 wrote it.

Modelling choices.
* Is one offence the special one? No. Čl. 195 st. 1 has drugs only, but every import, also one declared to the customs or sent by post, and sale abroad; čl. 214 st. 3 has every dangerous thing, but only when carried past customs
  control. The conditions cross (`conflict`), also when only the import and only the dangerous object are compared (`conflict_same_alternative`). 'Predmeti, roba ili supstance koji su opasni' is a class and is compared whole. If only
  drugs are compared, čl. 214 st. 3 is narrower by the evasion and the lighter band prevails (`settled_if_only_drugs`); if only what is carried past the customs, čl. 195 is narrower by the object (`settled_if_only_evasion`). The two point
  opposite ways and the text states neither.
* One offence or two: the same person carries the same thing over the same border. The danger of the thing to life, health or public security is in čl. 214 st. 3 itself, and the missing permit in its st. 2, so čl. 195 and 193 name no harm in
  this act that čl. 214 leaves out; čl. 214 adds the evasion of customs control. Only one description adds something: one offence (`docs/method/conflicts.md`, "Two penalty bands for one act"). This is the weak point: customs control can be taken as an interest of its own (chapter XVIII,
  offences against the economy and customs; čl. 193 and 195 stand in chapter XVII). Then nothing collides: `no_collision_if_two`.
* Conduct: the sentence the court fixes. Čl. 48 st. 1 lets it choose within the band (permission) and binds it to the band (duty). Mitigation (čl. 49, 50) lowers the floors; the witness has no ground for it.
* An adult offender, acting alone (čl. 193 st. 3, 195 st. 2, 215 and 250 have groups) and with intent (čl. 193 st. 4 has negligence).
-/

namespace BihLaw.Findings.Bih3577

/-- What is carried. -/
inductive Thing where
  /-- 'supstance ili preparate koji su propisom proglašeni opojnim drogama' (čl. 195 st. 1; čl. 1 st. 33) -/
  | drugs
  /-- 'oružja ili vojne opreme' (čl. 193 st. 1; čl. 1 st. 34) -/
  | weapons
  /-- Another thing dangerous to life, health or public security (poison, dangerous waste). -/
  | otherDangerous
  | harmless
  deriving DecidableEq, Repr

/-- 'opasni po život ili zdravlje ljudi ili predstavljaju opasnost za javnu sigurnost' (čl. 214 st. 3). -/
def Thing.dangerous : Thing → Bool
  | .harmless => false
  | _ => true

structure Case where
  thing : Thing
  /-- Carried 'preko carinske linije' (čl. 214); this is also the import or export of čl. 193 and 195. -/
  carriedOver : Bool
  /-- 'izbjegavajući mjere carinske kontrole' (čl. 214 st. 1, 2) -/
  evadesControl : Bool
  /-- 'robu veće vrijednosti', or carrying as an occupation (čl. 214 st. 1) -/
  greaterValue : Bool
  /-- 'robu čiji je uvoz ili izvoz zabranjen, ograničen ili zahtijeva posebno odobrenje ili dozvolu' (čl. 214 st. 2) -/
  restricted : Bool
  /-- 'bez odgovarajućeg odobrenja' (čl. 214 st. 2), 'neovlašteno' (čl. 195), 'bez dozvole' (čl. 193) -/
  noPermit : Bool
  /-- With a weapon, force or threat (čl. 214 st. 3). -/
  byForce : Bool
  /-- Another act of čl. 195 or 193 with the thing: international sale, brokering, transport. -/
  otherTraffic : Bool
  /-- The court finds particularly mitigating circumstances (čl. 49). -/
  mitigated : Bool
  deriving DecidableEq, Repr

/-- The sentence of prison, in months. -/
abbrev Sentence := Nat

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23",
    article }

/-- The band of čl. 214 st. 3: one to ten years; with mitigation from three months (čl. 50 st. 1 tač. d; tač. e has 30 days for the same floor, BIH-3559). -/
def bandSmuggling (s : Case) (c : Sentence) : Prop := (if s.mitigated then 3 else 12) ≤ c ∧ c ≤ 120

/-- The band of čl. 195 st. 1 and 193 st. 1: three to 20 years (čl. 42 st. 1); with mitigation from one year (čl. 50 st. 1 tač. b). -/
def bandTraffic (s : Case) (c : Sentence) : Prop := (if s.mitigated then 12 else 36) ≤ c ∧ c ≤ 240

/-- Čl. 214 st. 3: "Ako su krivičnim djelom iz st. 1. i 2. ovog člana preko carinske linije preneseni predmeti, roba ili supstance koji su opasni po život ili zdravlje ljudi ili predstavljaju opasnost za
javnu sigurnost, ili je to krivično djelo učinjeno upotrebom oružja, sile ili prijetnje, učinilac će se kazniti kaznom zatvora od jedne do deset godina." St. 1: "Ko preko carinske linije prenese robu veće vrijednosti,
izbjegavajući mjere carinske kontrole, ili ko se izbjegavajući mjere carinske kontrole bavi prenošenjem robe preko carinske linije". St. 2: "Ko bez odgovarajućeg odobrenja, izbjegavajući mjere carinske kontrole, preko carinske linije
prenese robu čiji je uvoz ili izvoz zabranjen, ograničen ili zahtijeva posebno odobrenje ili dozvolu nadležnog organa". All these conditions are encoded. -/
def dangerousSmuggling : Norm Case Sentence :=
  { source := kzSource "čl. 214 st. 1, 2, 3"
    scope := fun s => s.carriedOver = true ∧ s.evadesControl = true ∧ (s.greaterValue = true ∨ (s.restricted = true ∧ s.noPermit = true)) ∧
      (s.thing.dangerous = true ∨ s.byForce = true)
    deontic := .permission bandSmuggling }

/-- Čl. 195 st. 1: "Ko neovlašteno vrši međunarodnu prodaju ili prijenos ili nudi na prodaju ili radi prodaje kupuje, drži, prevozi ili prenosi, ili posreduje u međunarodnoj prodaji ili kupovini, šalje,
isporučuje, uvozi, izvozi ili na drugi način neovlašteno stavlja u međunarodni promet supstance ili preparate koji su propisom proglašeni opojnim drogama, kaznit će se kaznom zatvora najmanje tri godine."
Conditions encoded: drugs; no authorisation; import, export or another act of international traffic. -/
def drugTraffic : Norm Case Sentence :=
  { source := kzSource "čl. 195 st. 1"
    scope := fun s => s.thing = .drugs ∧ s.noPermit = true ∧ (s.carriedOver = true ∨ s.otherTraffic = true)
    deontic := .duty bandTraffic }

/-- Čl. 193 st. 1: "Ko uvozi, izvozi, prevozi ili posreduje u prometu oružja ili vojne opreme bez dozvole propisane zakonom Bosne i Hercegovine ili u suprotnosti s međunarodnim pravom, … kaznit će se
kaznom zatvora najmanje tri godine." Encoded: weapons; no permit; import, export or another act of the list. The breach of international law, false data for a permit and an unregistered contract, further alternatives, are left out: they only
add cases outside čl. 214. -/
def weaponTraffic : Norm Case Sentence :=
  { source := kzSource "čl. 193 st. 1"
    scope := fun s => s.thing = .weapons ∧ s.noPermit = true ∧ (s.carriedOver = true ∨ s.otherTraffic = true)
    deontic := .duty bandTraffic }

/-- Witness: a traveller carries heroin over the border, hidden from the customs officers. -/
def witness : Case :=
  { thing := .drugs, carriedOver := true, evadesControl := true, greaterValue := false, restricted := true, noPermit := true, byForce := false,
    otherTraffic := false, mitigated := false }

/-- The same with rifles and no permit. -/
def rifles : Case := { witness with thing := .weapons }

/-- Under čl. 214 only: poison carried past the customs. -/
def poison : Case := { witness with thing := .otherDangerous }

/-- The witness in words: a traveller, alone, carries heroin into BiH hidden from the customs officers; there is no ground for mitigation. They carry over the customs line, evading control and without a permit, a substance dangerous to
health whose import is forbidden (čl. 214 st. 3: one to ten years), and import a drug without authorisation (čl. 195 st. 1: at least three). Two years are allowed by the first and below the floor of the second. Neither article gives
way to the other. -/
theorem conflict : GenuineConflict dangerousSmuggling drugTraffic :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [dangerousSmuggling, witness, Thing.dangerous]),
      Norm.applies_of_no_exceptions rfl (by simp [drugTraffic, witness]),
      24, by simp [bandSmuggling, witness], by simp [bandTraffic, witness]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := poison) (by simp [dangerousSmuggling, poison, witness, Thing.dangerous]) (by simp [drugTraffic, poison]))
      (not_moreSpecific_of (t := { witness with evadesControl := false }) (by simp [drugTraffic, witness]) (by simp [dangerousSmuggling]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same for rifles carried past the customs without a permit (čl. 193 st. 1). -/
theorem conflict_weapons : GenuineConflict dangerousSmuggling weaponTraffic :=
  ⟨rifles,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [dangerousSmuggling, rifles, witness, Thing.dangerous]),
      Norm.applies_of_no_exceptions rfl (by simp [weaponTraffic, rifles, witness]),
      24, by simp [bandSmuggling, rifles, witness], by simp [bandTraffic, rifles, witness]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := poison) (by simp [dangerousSmuggling, poison, witness, Thing.dangerous]) (by simp [weaponTraffic, poison]))
      (not_moreSpecific_of (t := { rifles with evadesControl := false }) (by simp [weaponTraffic, rifles, witness]) (by simp [dangerousSmuggling]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The shared alternative alone, and the readings that settle it -/

/-- A norm read on a part of its cases only: the situations `e` embeds. Source, conditions and content are the norm's own. -/
def onPart {S : Type} (e : S → Case) (n : Norm Case Sentence) : Norm S Sentence :=
  { source := n.source
    scope := fun s => n.scope (e s)
    exceptions := n.exceptions.map fun x => { source := x.source, holds := fun s => x.holds (e s) }
    deontic := match n.deontic with
      | .duty f => .duty fun s c => f (e s) c
      | .permission p => .permission fun s c => p (e s) c }

/-- Carrying a restricted thing over the line without a permit, by the thing and the evasion of control. -/
structure Carrying where
  thing : Thing
  evadesControl : Bool
  deriving DecidableEq, Repr

def Carrying.case (s : Carrying) : Case := { witness with thing := s.thing, evadesControl := s.evadesControl }

/-- Compared on the import alone, the conditions still cross: the evasion on one side, the kind of thing on the other. -/
theorem conflict_same_alternative : GenuineConflict (onPart Carrying.case dangerousSmuggling) (onPart Carrying.case drugTraffic) :=
  ⟨⟨.drugs, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [onPart, dangerousSmuggling, Carrying.case, witness, Thing.dangerous]),
      Norm.applies_of_no_exceptions rfl (by simp [onPart, drugTraffic, Carrying.case, witness]),
      24, by simp [bandSmuggling, Carrying.case, witness], by simp [bandTraffic, Carrying.case, witness]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.otherDangerous, true⟩) (by simp [onPart, dangerousSmuggling, Carrying.case, witness, Thing.dangerous])
        (by simp [onPart, drugTraffic, Carrying.case]))
      (not_moreSpecific_of (t := ⟨.drugs, false⟩) (by simp [onPart, drugTraffic, Carrying.case, witness])
        (by simp [onPart, dangerousSmuggling, Carrying.case]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Reading not taken: only drugs are compared (`Bool`: the evasion). Čl. 214 st. 3 is then narrower and the lighter band prevails. -/
theorem settled_if_only_drugs :
    Settled (onPart (fun e : Bool => Carrying.case ⟨.drugs, e⟩) dangerousSmuggling) (onPart (fun e : Bool => Carrying.case ⟨.drugs, e⟩) drugTraffic) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => by simp [onPart, drugTraffic, Carrying.case, witness], false, by simp [onPart, drugTraffic, Carrying.case, witness],
      by simp [onPart, dangerousSmuggling, Carrying.case]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: only what is carried past the customs is compared. Čl. 195 st. 1 is then narrower by the thing and at least three years prevail. -/
theorem settled_if_only_evasion :
    Settled (onPart (fun t : Thing => Carrying.case ⟨t, true⟩) drugTraffic) (onPart (fun t : Thing => Carrying.case ⟨t, true⟩) dangerousSmuggling) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t h
      have h : t = .drugs := h.1
      subst h
      simp [onPart, dangerousSmuggling, Carrying.case, witness, Thing.dangerous],
      .otherDangerous, by simp [onPart, dangerousSmuggling, Carrying.case, witness, Thing.dangerous], by simp [onPart, drugTraffic, Carrying.case]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 53 st. 1: 'Ako je počinilac jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za
svako od tih krivičnih djela'. -/

/-- A sentence fixed for one of two offences: `first` tells whether it is the one for čl. 214 st. 3. -/
structure Fixing where
  first : Bool
  sentence : Sentence

/-- The band of čl. 214 st. 3, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := dangerousSmuggling.source, scope := dangerousSmuggling.scope
    deontic := .permission fun s f => f.first = true ∧ bandSmuggling s f.sentence }

/-- The band of čl. 195 st. 1, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := drugTraffic.source, scope := drugTraffic.scope
    deontic := .duty fun s f => f.first = false → bandTraffic s f.sentence }

/-- On the reading not taken (two offences) nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3577
