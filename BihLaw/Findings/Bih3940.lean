import BihLaw.Findings.Bih3756

/-!
# BIH-3940: the prison director orders the control of prisoners' letters and calls (RS law on the execution of sanctions čl. 96 st. 2) vs the secrecy of correspondence may be departed from only on a court decision (Ustav Republike Srpske čl. 22 st. 2)

Formalized in MH-2635.

**The law**:
* čl. 96 st. 2: 'U Ustanovama zatvorenog tipa i zatvorenim odjeljenjima Ustanove, ako to nalažu razlozi bezbjednosti, direktor Ustanove može donijeti odluku da se pisma i telefonski razgovori kontrolišu, o čemu obavještava zatvorenika.'
  'Razlozi bezbjednosti' is an `OpenTerm`; the director determines it.
* čl. 198 st. 2: 'Zatvorenicima koji izdržavaju kaznu doživotnog zatvora može se vršiti kontrola pisama i telefonskih razgovora, sa čim mora biti upoznat zatvorenik.' No reason is asked for, so `conflict_life` needs no open term.
Neither names a court. Čl. 3 st. 2 and 3 (restrictions only as the law provides, minimal and proportionate) ask for no court either.

**The Constitution**, čl. 22: st. 1 'Sloboda i tajnost dopisivanja i drugih oblika opštenja su nepovredivi.' St. 2 'Zakonom se može propisati da se samo na osnovu odluke suda može odstupiti od načela nepovredivosti slobode i tajnosti dopisivanja i
drugih oblika opštenja, ako je to neophodno radi provođenja krivičnog postupka ili radi bezbjednosti Republike.' It has no exception for prisoners. That čl. 22 binds directly: `Bih3756`.

**Readings of 'kontrola'** (`Control`): `.contents`, reading and listening; `.objects`, letters are only checked for forbidden objects. A call has no objects, so its control is listening on both (`conflict_for_calls`).

**Readings of the Constitution** (`Reading`):
* `.ownDecision`, the theorem's: a court decision on departing from the secrecy.
* `.sentence`: the judgment that imposed the prison sentence is the 'odluka suda'. Then nothing collides where the control is necessary (`no_collision_if_sentence_is_enough`). Not taken: the judgment decides on liberty and says nothing of letters, and čl. 3 st. 2
  of the law itself leaves prisoners the rights the judgment did not take.
* `.convention`: čl. 8 st. 2 of the European Convention (through čl. 49 st. 5) replaces the court decision (`no_collision_if_convention_standard`). Not taken, for the reasons in `Bih3756`.

**Priority**: the Constitution is the norm to apply (`constitution_prevails`), which does not cure the law.
-/

namespace BihLaw.Findings.Bih3940

open Bih3756 (ustavSource unsettled prevails)

/-- The RS law on the execution of criminal and misdemeanour sanctions, as consolidated in `corpus/`. BIH-3941 and 3942 use it too. -/
def sanctionsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

inductive Medium where
  | letter
  | call
  deriving Repr, DecidableEq

/-- A prisoner's letter or telephone call. -/
structure Message where
  medium : Medium
  /-- the prisoner is in a closed prison or a closed section (čl. 96 st. 2) -/
  closedPrison : Bool
  /-- the prisoner serves a life sentence (čl. 198 st. 2) -/
  lifeSentence : Bool
  /-- the prisoner has been told of the control (čl. 96 st. 2, 198 st. 2) -/
  informed : Bool
  /-- the prison sentence was imposed by a court's judgment -/
  sentencedByCourt : Bool
  /-- a court has decided that the secrecy of this prisoner's communication may be departed from -/
  courtDecided : Bool
  /-- the control is necessary for criminal proceedings or the security of the Republic (Constitution čl. 22 st. 2) -/
  necessary : Bool
  deriving Repr

/-- What the prison does with it. -/
inductive Conduct where
  | leave
  | checkObjects
  | takeContents
  deriving Repr, DecidableEq

inductive Control where
  | contents
  | objects
  deriving Repr, DecidableEq

/-- What 'kontrola' lets the prison do. -/
def Control.allows : Control → Message → Conduct → Prop
  | .contents, _, c => c = .takeContents ∨ c = .checkObjects
  | .objects, s, c => c = .checkObjects ∨ (c = .takeContents ∧ s.medium = .call)

inductive Reading where
  | ownDecision
  | sentence
  | convention
  deriving Repr, DecidableEq

/-- What 'na osnovu odluke suda' asks for on each reading. -/
def Reading.basis : Reading → Message → Prop
  | .ownDecision, s => s.courtDecided = true
  | .sentence, s => s.courtDecided = true ∨ s.sentencedByCourt = true
  | .convention, _ => True

/-- 'ako to nalažu razlozi bezbjednosti' (čl. 96 st. 2). -/
def securityReasons : OpenTerm Message :=
  { term := "ako to nalažu razlozi bezbjednosti"
    source := sanctionsSource "čl. 96 st. 2"
    decidedBy := "the prison director"
    why := "the law does not say what reasons of security are or when they require the control" }

/-- Čl. 96 st. 2 (quoted above): a closed prison, reasons of security, the prisoner told. Allowed: the control. -/
def directorMay (k : Control) : Norm Message Conduct :=
  { source := sanctionsSource "čl. 96 st. 2"
    scope := fun s => s.closedPrison = true ∧ securityReasons.Holds s ∧ s.informed = true
    deontic := .permission k.allows }

/-- Čl. 198 st. 2 (quoted above): a prisoner serving life, told of the control. Allowed: the control. -/
def lifeMay (k : Control) : Norm Message Conduct :=
  { source := sanctionsSource "čl. 198 st. 2"
    scope := fun s => s.lifeSentence = true ∧ s.informed = true
    deontic := .permission k.allows }

/-- Constitution čl. 22 (quoted above), for all communication. Compliant: the contents stay secret, or the departure is necessary and has the basis the reading asks for. -/
def secrecy (r : Reading) : Norm Message Conduct :=
  { source := ustavSource "čl. 22 st. 2"
    scope := fun _ => True
    deontic := .duty fun s c => c = .takeContents → s.necessary = true ∧ r.basis s }

/-- A letter of a prisoner in a closed prison; the control is supposed necessary, which favours the law; no court has decided on it. -/
def letterWitness : Message := ⟨.letter, true, false, true, true, false, true⟩

/-- The same with a telephone call. -/
def callWitness : Message := ⟨.call, true, false, true, true, false, true⟩

/-- A letter of a prisoner serving life. -/
def lifeWitness : Message := ⟨.letter, true, true, true, true, false, true⟩

theorem secrecy_applies (r : Reading) (s : Message) : (secrecy r).applies s := Norm.applies_of_no_exceptions rfl trivial

theorem director_applies (k : Control) (h : securityReasons.Holds letterWitness) : (directorMay k).applies letterWitness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, h, rfl⟩

/-- The witness in words: the director of a closed prison finds that reasons of security require it and decides that a prisoner's letters are read; the prisoner is told. The prisoner writes to a friend and the letter is read. No court has decided on the
prisoner's letters. Čl. 96 st. 2 allows that. The Constitution allows a departure from the secrecy of letters only on the basis of a court decision. The hypothesis is the director's finding. -/
theorem conflict (h : securityReasons.Holds letterWitness) : GenuineConflict (directorMay .contents) (secrecy .ownDecision) :=
  ⟨letterWitness, ⟨director_applies _ h, secrecy_applies _ _, .takeContents, .inl rfl, fun hc => Bool.noConfusion (hc rfl).2⟩, unsettled rfl rfl id id⟩

/-- A prisoner serving life: čl. 198 st. 2 asks for no reason, so nothing is left to a determination. -/
theorem conflict_life : GenuineConflict (lifeMay .contents) (secrecy .ownDecision) :=
  ⟨lifeWitness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, secrecy_applies _ _, .takeContents, .inl rfl, fun hc => Bool.noConfusion (hc rfl).2⟩,
    unsettled rfl rfl id id⟩

/-- Even if letters were only checked for objects, listening to calls collides. -/
theorem conflict_for_calls (h : securityReasons.Holds callWitness) : GenuineConflict (directorMay .objects) (secrecy .ownDecision) :=
  ⟨callWitness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h, rfl⟩, secrecy_applies _ _, .takeContents, .inr ⟨rfl, rfl⟩,
    fun hc => Bool.noConfusion (hc rfl).2⟩, unsettled rfl rfl id id⟩

theorem constitution_prevails (h : securityReasons.Holds letterWitness) : Prevails (secrecy .ownDecision) (directorMay .contents) letterWitness :=
  prevails rfl rfl rfl id id (secrecy_applies _ _) (director_applies _ h)

/-! ## Controls -/

/-- If 'kontrola' of a letter is only a check for objects, letters collide with nothing. -/
theorem no_collision_for_letters_if_objects (r : Reading) (s : Message) (hm : s.medium = .letter) : ¬ Collide (directorMay .objects) (secrecy r) s := by
  rintro ⟨_, _, c, hc, h⟩
  rcases hc with rfl | ⟨_, hc⟩
  · exact h fun h => Conduct.noConfusion h
  · rw [hm] at hc
    exact Medium.noConfusion hc

/-- If the judgment that imposed the sentence is the court decision, a necessary control collides with nothing. -/
theorem no_collision_if_sentence_is_enough (k : Control) (s : Message) (hn : s.necessary = true) (hs : s.sentencedByCourt = true) :
    ¬ Collide (directorMay k) (secrecy .sentence) s := by
  rintro ⟨_, _, _, _, h⟩
  exact h fun _ => ⟨hn, .inr hs⟩

/-- If the Convention's standard replaced the court decision, a necessary control collides with nothing. -/
theorem no_collision_if_convention_standard (k : Control) (s : Message) (hn : s.necessary = true) : ¬ Collide (directorMay k) (secrecy .convention) s := by
  rintro ⟨_, _, _, _, h⟩
  exact h fun _ => ⟨hn, trivial⟩

/-- Where a court has decided on it, a necessary control collides with nothing. -/
theorem no_collision_if_court_decided (k : Control) (s : Message) (hn : s.necessary = true) (hc : s.courtDecided = true) :
    ¬ Collide (directorMay k) (secrecy .ownDecision) s := by
  rintro ⟨_, _, _, _, h⟩
  exact h fun _ => ⟨hn, hc⟩

end BihLaw.Findings.Bih3940
