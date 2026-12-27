import BihLaw.Defeasible

/-!
# BIH-3819: domestic violence on the ground of sex in Brčko District: a fine or up to three years (Brčko čl. 218 st. 1, 2) vs six months to five years (state Zakon o ravnopravnosti spolova čl. 29)

Formalized in MH-2487, together with its twins BIH-3814 to 3820; the entity and District codes are never compared with each other.

**State Zakon o ravnopravnosti spolova** (32/10, official consolidated text), čl. 29: 'Ko na osnovu spola vrši nasilje, uznemiravanje ili seksualno uznemiravanje kojim se ugrozi mir, duševno zdravlje i tjelesni integritet kaznit će se
kaznom zatvora od 6 mjeseci do 5 godina.'
* Of its three acts the model takes violence. čl. 6 st. 2: 'Nasilje po osnovu spola je svako djelovanje kojim se nanosi ili može biti nanijeta fizička, psihička, seksualna ili ekonomska šteta ili patnja, kao i prijetnja takvim djelovanjem koje sputavaju osobu ili grupu osoba da uživa u svojim ljudskim pravima i slobodama …'; st. 3 tač. a counts 'nasilje koje se dešava u porodici ili domaćinstvu' in it.
* 'Mir, duševno zdravlje **i** tjelesni integritet': all three must be in danger.

**Krivični zakon Brčko distrikta Bosne i Hercegovine**, čl. 218:
* st. 1: 'Ko nasiljem, drskim ili bezobzirnim ponašanjem ugrožava mir, tjelesnu cjelovitost ili duševno zdravlje člana svoje porodice, ili mu nanosi ekonomsku štetu, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.' Danger to one of them is enough. The economic damage is left out of the model.
* st. 2: the same act against a family member 's kojime živi u zajedničkom domaćinstvu', with the same punishment. The two paragraphs are one norm here.
* st. 3 (a weapon or a child present, three months to three years), st. 4 (grave injury or a child victim, one to five years), st. 5 and 6 (death) are left out as an exception.
* čl. 49 st. 2: an offence out of hatred gets a higher sentence, but within the band.

**Do both govern the case?** Each says so of itself: state Krivični zakon čl. 8 st. 1, which with čl. 1 st. 1 and čl. 13 st. 1 covers the offences of all laws of BiH; this code čl. 12 st. 1: 'Krivično zakonodavstvo Brčko distrikta primjenjuje se prema svakom ko na teritoriji Brčko distrikta učini krivično djelo.' Neither names the other, so `yields` and `overrides` stay empty.
Čl. 32 st. 2 of the state law orders all state and entity laws to be aligned with it within six months. That speaks to lawmakers and says nothing about which band a court applies before they do.

**Which court?** The Court of BiH has the offences of all state laws (Zakon o Sudu BiH čl. 7 st. 1); those of the other codes only in the cases of st. 2. If each law spoke only to the courts of its own level, nothing would collide:
`no_collision_if_by_court`. No text read says so.

**One offence or two?** The same person, the same act, the same victim. The harms are the same ones: peace, bodily integrity and mental health. The code adds the family tie, čl. 29 the ground of sex, and the state law itself counts violence in the family as violence on the ground of sex (čl. 6 st. 3 tač. a). That the code puts the offence in its chapter on marriage and the family is a hint at another protected interest and decides nothing alone. It is read as one offence described twice. Čl. 4 of the state law on criminal procedure
('Niko ne može biti ponovno suđen za djelo za koje je već bio suđen') speaks for one punishment for the act. Were they two offences, each band would bound its own sentence (state Krivični zakon čl. 53 st. 1, the District's code čl. 54 st. 1):
`no_collision_if_two`. Nothing in the texts decides it; this is the main doubt.

**How a band is read** (as in BIH-0096 and BIH-3587): a power of the court to choose any sentence within it, and a duty to stay within it (state čl. 48 st. 1, the District's code čl. 49 st. 1: 'odmjeriti kaznu u granicama koje su zakonom propisane za to
krivično djelo'). As two duties only, the bands overlap and a sentence in the common part meets both: `common_sentence`.

**Priority.** Two legal orders, one rank: neither *lex specialis* nor *lex posterior* applies. The conditions cross anyway (`conditions_cross`): the code does not ask for the ground, čl. 29 does not ask for a family tie.

**Units.** Prison in months; where a band has no lower limit the code's general minimum fills it (čl. 43 st. 1, thirty days), thirty days counted as one month. The amount of a fine is not modelled.
-/

namespace BihLaw.Findings.Bih3819

def stateSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o ravnopravnosti spolova u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 32/10 (consolidated text of 16/03 and 102/09)", article := "čl. 29" }

def codeSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- The court that tries the case. -/
inductive Court where
  | ofBiH
  | local
  deriving Repr, DecidableEq

/-- An act against another person, committed in Brčko District. -/
structure Case where
  /-- done because of the victim's sex -/
  groundOfSex : Bool
  /-- physical or mental violence: harm or suffering is inflicted -/
  violence : Bool
  /-- it keeps the victim from enjoying their rights and freedoms (čl. 6 st. 2 of the state law) -/
  hindersRights : Bool
  /-- other insolent or ruthless conduct -/
  insolent : Bool
  /-- the victim is a member of the offender's family -/
  familyMember : Bool
  /-- the victim's peace is in danger -/
  peace : Bool
  /-- the victim's mental health is in danger -/
  mental : Bool
  /-- the victim's bodily integrity is in danger -/
  body : Bool
  /-- a case of the graver paragraphs (čl. 218 st. 3, 4, 5, 6) -/
  graver : Bool
  /-- the court finds particularly mitigating circumstances -/
  mitigated : Bool
  court : Court
  deriving Repr

/-- The punishment: a fine, or months of prison. -/
inductive Sentence where
  | fine
  | prison (months : Nat)
  deriving Repr, DecidableEq

/-- čl. 218 st. 3, 4, 5, 6: the graver forms have their own bands. -/
def graverForms : Exception Case :=
  { source := codeSource "čl. 218 st. 3, 4, 5, 6", holds := fun s => s.graver = true }

/-- Čl. 29: every condition, for violence. -/
def stateScope (s : Case) : Prop :=
  s.groundOfSex = true ∧ s.violence = true ∧ s.hindersRights = true ∧ s.peace = true ∧ s.mental = true ∧ s.body = true

/-- The conditions of the code's article. -/
def codeScope (s : Case) : Prop :=
  (s.violence = true ∨ s.insolent = true) ∧ s.familyMember = true ∧ (s.peace = true ∨ s.mental = true ∨ s.body = true)

/-- The band of čl. 29: prison from six months to five years; no fine. With particularly mitigating circumstances the floor falls to thirty days (state Krivični zakon čl. 49, 50 st. 1 tač. e, read for floors under a year). -/
def inStateBand (s : Case) : Sentence → Prop
  | .fine => False
  | .prison m => (if s.mitigated then 1 else 6) ≤ m ∧ m ≤ 60

/-- Čl. 29 as a power: the court may choose any sentence in the band. -/
def statePower : Norm Case Sentence :=
  { source := stateSource, scope := stateScope, deontic := .permission inStateBand }

/-- Čl. 29 as a limit: the court must stay in the band. -/
def stateLimit : Norm Case Sentence :=
  { source := stateSource, scope := stateScope, deontic := .duty inStateBand }

/-- The band of čl. 218 st. 1, 2. Mitigation only lowers it and is left out: no theorem here rests on its floor. -/
def inCodeBand : Sentence → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ 36

/-- čl. 218 st. 1, 2 as a limit. -/
def codeBand : Norm Case Sentence :=
  { source := codeSource "čl. 218 st. 1, 2"
    scope := codeScope
    exceptions := [graverForms]
    deontic := .duty fun _ => inCodeBand }

/-- čl. 218 st. 1, 2 as a power. -/
def codePower : Norm Case Sentence :=
  { codeBand with deontic := .permission fun _ => inCodeBand }

/-- A husband beats and humiliates his wife because she is a woman and so endangers her peace, mental health and body; no weapon, no grave injury, no child as victim or present. No particularly mitigating circumstances. -/
def witness : Case :=
  { groundOfSex := true, violence := true, hindersRights := true, insolent := false, familyMember := true, peace := true, mental := true, body := true, graver := false, mitigated := false, court := .ofBiH }

theorem state_applies : statePower.applies witness :=
  ⟨by simp [statePower, stateScope, witness], fun _ he => nomatch he⟩

theorem code_applies : codeBand.applies witness :=
  ⟨by simp [codeBand, codeScope, witness], fun e he hs => by
      cases List.mem_singleton.1 he
      exact Bool.noConfusion hs⟩

/-- The witness in words: a husband beats and humiliates his wife because she is a woman and so endangers her peace, mental health and body; no weapon, no grave injury, no child as victim or present. Both articles describe the act. Four years in prison are within the band of čl. 29 and above the ceiling of the code (36 months), which no mitigation lifts. -/
theorem conflict : GenuineConflict statePower codeBand :=
  ⟨witness, ⟨state_applies, code_applies, .prison 48, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The other end: a fine is allowed by the code and is not a sentence čl. 29 allows. -/
theorem conflict_floor : GenuineConflict codePower stateLimit :=
  ⟨witness, ⟨code_applies, state_applies, .fine, trivial, fun h => h⟩, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- If each law spoke only to the courts of its own level, no case would fall under both. -/
theorem no_collision_if_by_court (s : Case) :
    ¬ Collide { statePower with scope := fun t => statePower.scope t ∧ t.court = .ofBiH } { codeBand with scope := fun t => codeBand.scope t ∧ t.court = .local } s :=
  fun h => Court.noConfusion (h.1.1.2.symm.trans h.2.1.1.2)

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the first norm. -/
structure Fixing where
  first : Bool
  sentence : Sentence

/-- What a norm says when its band bounds only the sentence for its own offence. -/
def ownOffence (first : Bool) : Deontic Case Sentence → Deontic Case Fixing
  | .duty f => .duty fun s c => c.first = first → f s c.sentence
  | .permission p => .permission fun s c => c.first = first ∧ p s c.sentence

/-- Were the act two offences, nothing would collide. -/
theorem no_collision_if_two (s : Case) :
    ¬ Deontic.Clash (ownOffence true statePower.deontic) (ownOffence false codeBand.deontic) s := by
  intro ⟨_, h, hn⟩
  exact hn fun h' => Bool.noConfusion (h.1.symm.trans h')

/-- Ten months stay within both bands. -/
theorem common_sentence : inStateBand witness (.prison 10) ∧ inCodeBand (.prison 10) := ⟨⟨by decide, by decide⟩, ⟨by decide, by decide⟩⟩

/-- Neither norm's conditions are narrower than the other's: the code does not ask for the ground, čl. 29 does not ask for a family tie. -/
theorem conditions_cross : ¬ MoreSpecific statePower codeBand ∧ ¬ MoreSpecific codeBand statePower := by
  constructor
  · intro h
    have := h.1 { witness with familyMember := false } (by simp [statePower, stateScope, witness])
    simp [codeBand, codeScope, witness] at this
  · intro h
    have := h.1 { witness with groundOfSex := false } (by simp [codeBand, codeScope, witness])
    simp [statePower, stateScope, witness] at this

end BihLaw.Findings.Bih3819
