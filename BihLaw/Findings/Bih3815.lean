import BihLaw.Defeasible

/-!
# BIH-3815: sexual harassment on the ground of sex in Republika Srpska: a fine or up to one year (RS čl. 170 st. 1) vs six months to five years (state Zakon o ravnopravnosti spolova čl. 29)

Formalized in MH-2487, together with its twins BIH-3814 to 3820; the entity and District codes are never compared with each other.

**State Zakon o ravnopravnosti spolova** (32/10, official consolidated text), čl. 29: 'Ko na osnovu spola vrši nasilje, uznemiravanje ili seksualno uznemiravanje kojim se ugrozi mir, duševno zdravlje i tjelesni integritet kaznit će se
kaznom zatvora od 6 mjeseci do 5 godina.'
* Of its three acts the model takes sexual harassment. čl. 5 st. 2: 'Seksualno uznemiravanje je svaki neželjeni oblik verbalnog, neverbalnog ili fizičkog ponašanja spolne prirode kojim se želi povrijediti dostojanstvo osobe ili grupe osoba, ili kojim se postiže takav učinak, naročito kad to ponašanje stvara zastrašujuće … okruženje.' The environment is an example ('naročito'), not a condition.
* 'Mir, duševno zdravlje **i** tjelesni integritet': all three must be in danger.

**Krivični zakonik Republike Srpske**, čl. 170:
* st. 1: 'Ko polno uznemirava drugo lice, kazniće se novčanom kaznom ili kaznom zatvora do jedne godine.'
* st. 4: 'Polno uznemiravanje je svako verbalno, neverbalno ili fizičko neželjeno ponašanje polne prirode koje je usmjereno na povredu dostojanstva nekog lica u sferi polnog života, a koje izaziva strah ili stvara neprijateljsko, ponižavajuće ili uvredljivo okruženje.' Here the conduct must be directed at dignity; the effect alone is not enough.
* st. 2 (dependent or vulnerable victim, up to two years) and st. 3 (computer network or other communication, six months to three years) are the graver forms, left out as an exception.
* čl. 52 st. 3: hatred, which čl. 123 st. 1 tač. 21 ties to sex too, is an aggravating circumstance within the band; it does not move it.

**Do both govern the case?** Each says so of itself: state Krivični zakon čl. 8 st. 1, which with čl. 1 st. 1 and čl. 13 st. 1 covers the offences of all laws of BiH; this code čl. 10 st. 1: 'Krivično zakonodavstvo Republike Srpske važi za svakog ko na njenoj teritoriji učini krivično djelo.' Neither names the other, so `yields` and `overrides` stay empty.
Čl. 32 st. 2 of the state law orders all state and entity laws to be aligned with it within six months. That speaks to lawmakers and says nothing about which band a court applies before they do.

**Which court?** The Court of BiH has the offences of all state laws (Zakon o Sudu BiH čl. 7 st. 1); those of the other codes only in the cases of st. 2. If each law spoke only to the courts of its own level, nothing would collide:
`no_collision_if_by_court`. No text read says so.

**One offence or two?** The same person, the same act, the same victim. The code's article does not name the danger to peace, health and body, nor the ground; čl. 29 adds them. The harm to dignity is in both definitions. So one description only adds something to the other, and there is no second victim and no second protected interest that one of them leaves out. It is read as one offence described twice. Čl. 4 of the state law on criminal procedure
('Niko ne može biti ponovno suđen za djelo za koje je već bio suđen') speaks for one punishment for the act. Were they two offences, each band would bound its own sentence (state Krivični zakon čl. 53 st. 1, the entity code čl. 56 st. 1):
`no_collision_if_two`. Nothing in the texts decides it; this is the main doubt.

**How a band is read** (as in BIH-0096 and BIH-3587): a power of the court to choose any sentence within it, and a duty to stay within it (state čl. 48 st. 1, the entity code čl. 52 st. 1: 'odmjeriti kaznu u granicama koje su zakonom propisane za to
krivično djelo'). As two duties only, the bands overlap and a sentence in the common part meets both: `common_sentence`.

**Priority.** Two legal orders, one rank: neither *lex specialis* nor *lex posterior* applies. The conditions cross anyway (`conditions_cross`): the code does not ask for the ground or the danger, čl. 29 does not ask for a hostile environment.

**Units.** Prison in months; where a band has no lower limit the code's general minimum fills it (čl. 46 st. 1, three months), thirty days counted as one month. The amount of a fine is not modelled.
-/

namespace BihLaw.Findings.Bih3815

def stateSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o ravnopravnosti spolova u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 32/10 (consolidated text of 16/03 and 102/09)", article := "čl. 29" }

def codeSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- The court that tries the case. -/
inductive Court where
  | ofBiH
  | local
  deriving Repr, DecidableEq

/-- An act against another person, committed in Republika Srpska. -/
structure Case where
  /-- done because of the victim's sex -/
  groundOfSex : Bool
  /-- unwanted verbal, non-verbal or physical conduct of a sexual nature -/
  unwantedSexual : Bool
  /-- meant to violate the victim's dignity -/
  dignityAim : Bool
  /-- in fact violates it -/
  dignityHurt : Bool
  /-- causes fear or a hostile, humiliating or insulting environment -/
  hostileSetting : Bool
  /-- the victim's peace is in danger -/
  peace : Bool
  /-- the victim's mental health is in danger -/
  mental : Bool
  /-- the victim's bodily integrity is in danger -/
  body : Bool
  /-- a case of the graver paragraphs (čl. 170 st. 2, 3) -/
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

/-- čl. 170 st. 2, 3: the graver forms have their own bands. -/
def graverForms : Exception Case :=
  { source := codeSource "čl. 170 st. 2, 3", holds := fun s => s.graver = true }

/-- Čl. 29: every condition, for sexual harassment. -/
def stateScope (s : Case) : Prop :=
  s.groundOfSex = true ∧ s.unwantedSexual = true ∧ (s.dignityAim = true ∨ s.dignityHurt = true) ∧ s.peace = true ∧ s.mental = true ∧ s.body = true

/-- The conditions of the code's article. -/
def codeScope (s : Case) : Prop :=
  s.unwantedSexual = true ∧ s.dignityAim = true ∧ s.hostileSetting = true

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

/-- The band of čl. 170 st. 1. Mitigation only lowers it and is left out: no theorem here rests on its floor. -/
def inCodeBand : Sentence → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ 12

/-- čl. 170 st. 1 as a limit. -/
def codeBand : Norm Case Sentence :=
  { source := codeSource "čl. 170 st. 1"
    scope := codeScope
    exceptions := [graverForms]
    deontic := .duty fun _ => inCodeBand }

/-- čl. 170 st. 1 as a power. -/
def codePower : Norm Case Sentence :=
  { codeBand with deontic := .permission fun _ => inCodeBand }

/-- A man follows, insults and touches a woman he does not know for months because she is a woman; she lives in fear, her health and her bodily safety are in danger; she is neither dependent on him nor especially vulnerable, and he acts in person, not through a network. No particularly mitigating circumstances. -/
def witness : Case :=
  { groundOfSex := true, unwantedSexual := true, dignityAim := true, dignityHurt := true, hostileSetting := true, peace := true, mental := true, body := true, graver := false, mitigated := false, court := .ofBiH }

theorem state_applies : statePower.applies witness :=
  ⟨by simp [statePower, stateScope, witness], fun _ he => nomatch he⟩

theorem code_applies : codeBand.applies witness :=
  ⟨by simp [codeBand, codeScope, witness], fun e he hs => by
      cases List.mem_singleton.1 he
      exact Bool.noConfusion hs⟩

/-- The witness in words: a man follows, insults and touches a woman he does not know for months because she is a woman; she lives in fear, her health and her bodily safety are in danger; she is neither dependent on him nor especially vulnerable, and he acts in person, not through a network. Both articles describe the act. Four years in prison are within the band of čl. 29 and above the ceiling of the code (12 months), which no mitigation lifts. -/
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

/-- Neither norm's conditions are narrower than the other's: the code does not ask for the ground or the danger, čl. 29 does not ask for a hostile environment. -/
theorem conditions_cross : ¬ MoreSpecific statePower codeBand ∧ ¬ MoreSpecific codeBand statePower := by
  constructor
  · intro h
    have := h.1 { witness with hostileSetting := false } (by simp [statePower, stateScope, witness])
    simp [codeBand, codeScope, witness] at this
  · intro h
    have := h.1 { witness with groundOfSex := false } (by simp [codeBand, codeScope, witness])
    simp [statePower, stateScope, witness] at this

end BihLaw.Findings.Bih3815
