import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0743, cross-check (MH-1125)

Second formalization, written without reading `BihLaw.Findings.Bih0743` or the finding's explanation
(`docs/method/cross-check.md`). From the claim and the text in
`corpus/canton-bosansko-podrinjski/zakon-o-policijskim-sluzbenicima-bosansko-podrinjskog-kantona-gorazde/`.

**The permission.** čl. 32 st. 2: "U toku izvršavanja policijskih zadataka na unutrašnjim plovnim putevima, policijski
službenik ima pravo upotrijebiti vatreno oružje ako se plovilo za kojim se vrši potjera ne zaustavi nakon što mu je
upućen vidljiv ili čujan signal da se zaustavi i to sa razdaljine sa koje je nedvojbeno moguće primiti i razumjeti
takav signal."

**The prohibition.** čl. 31 st. 2: "Vatreno oružje ne može se koristiti samo iz razloga da bi se spriječio bijeg osobe,
osim ako je to jedini način odbrane od direktnog napada ili opasnosti za život policjskog službenika ili druge osobe i
u slučajevima bijega osoba iz člana 30. stav (2) tačke c) i d) ovog Zakona."

**Readings.**

* The general limits on force bind the officer on the water too, so each is an exception to the permission: čl. 9 st. 1
  and čl. 28 st. 1 (proportionality, necessity: open terms), čl. 28 st. 2 and 3 (warnings and orders would not do; a
  warning given or excused), čl. 29 st. 1, čl. 30 st. 1 (other force failed or would fail), čl. 31 st. 1.
* čl. 31 st. 2 is not made such an exception: neither article refers to the other, and čl. 32 st. 2 states a right whose
  conditions do not mention an attack, a danger to life or an offence of čl. 30 st. 2.
* "samo iz razloga": why the firearm would be used is a fact of the situation. Pursuit of a vessel that does not stop
  may have that one reason (the person aboard is getting away) or another (the vessel is about to ram a ferry), so
  čl. 32 st. 2 is not a special case of čl. 31 st. 2: their conditions cross.
* "i u slučajevima bijega osoba …" adds a second exception; the two are alternatives.
* čl. 32 st. 1 is on vehicles ("vozila"), which the article's heading sets beside vessels ("plovilima"); it does not
  limit st. 2.

**Priority.** One act and no clause on priority: no rule decides.
-/

namespace BihLaw.Findings.Bih0743CrossCheck

open BihLaw

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21",
    article }

/-- Why a firearm would be used. -/
inductive Reason where
  /-- only to prevent a person's escape -/
  | onlyEscape
  /-- another reason, alone or beside the escape -/
  | another
  deriving Repr, DecidableEq

/-- A police officer who could use a firearm. -/
structure Situation where
  /-- carrying out police tasks on inland waterways -/
  onInlandWaterway : Bool
  /-- a vessel is being pursued -/
  vesselPursued : Bool
  /-- it was given a visible or audible signal to stop -/
  signalGiven : Bool
  /-- from a distance at which the signal can undoubtedly be received and understood -/
  signalUnderstandable : Bool
  /-- it stopped after the signal -/
  stopped : Bool
  reason : Reason
  /-- the only defence against a direct (immediate) attack or a danger to the life of the officer or another -/
  onlyDefence : Bool
  /-- čl. 30 st. 2 tač. c: caught in, or sought for, an offence punishable by at least ten years, not otherwise stopped -/
  person30c : Bool
  /-- čl. 30 st. 2 tač. d: suspected or accused of such an offence, or escaped from prison for it, not otherwise stopped -/
  person30d : Bool
  /-- čl. 28 st. 2: warnings and orders would probably not achieve the aim -/
  warningsWouldFail : Bool
  /-- čl. 28 st. 3: a warning was given, or could be left out -/
  warnedOrExcused : Bool
  /-- čl. 30 st. 1: other force was ineffective or would probably not succeed -/
  otherForceFails : Bool
  /-- čl. 29 st. 1: a child, an elderly, disabled or visibly ill person, or a visibly pregnant woman -/
  protectedPerson : Bool
  /-- čl. 29 st. 1: who directly endangers a life, or is in a group against which such force is allowed -/
  protectionLost : Bool
  /-- čl. 31 st. 1: the use would endanger the lives of other people, or is against a minor -/
  othersOrMinor : Bool
  deriving Repr, DecidableEq

/-- čl. 9 st. 1. -/
def proportionate : OpenTerm Situation :=
  { term := "prikladna i proporcionalna potrebi radi koje se poduzima",
    source := src "čl. 9 st. 1",
    decidedBy := "policijski službenik, a zatim policijski komesar u ocjeni zakonitosti i pravilnosti (čl. 33 st. 3)",
    why := "a weighing of the force against the need in the particular pursuit" }

/-- čl. 28 st. 1. -/
def necessary : OpenTerm Situation :=
  { term := "samo kada je to neophodno potrebno i isključivo u mjeri potrebnoj radi ostvarenja zakonitog cilja",
    source := src "čl. 28 st. 1",
    decidedBy := "policijski službenik, a zatim policijski komesar u ocjeni zakonitosti i pravilnosti (čl. 33 st. 3)",
    why := "whether the force and its measure were needed depends on the particular pursuit" }

/-- What the officer does: `true` is using the firearm. -/
abbrev Conduct := Bool

/-- čl. 32 st. 2: police tasks on inland waterways, a pursued vessel that did not stop after a visible or audible signal
from a distance at which it can undoubtedly be received and understood. -/
def vesselRight : Norm Situation Conduct :=
  { source := src "čl. 32 st. 2",
    scope := fun s => s.onInlandWaterway = true ∧ s.vesselPursued = true ∧ s.signalGiven = true ∧
      s.signalUnderstandable = true ∧ s.stopped = false,
    exceptions :=
      [{ source := src "čl. 9 st. 1", holds := fun s => ¬ proportionate.Holds s },
       { source := src "čl. 28 st. 1", holds := fun s => ¬ necessary.Holds s },
       { source := src "čl. 28 st. 2", holds := fun s => s.warningsWouldFail = false },
       { source := src "čl. 28 st. 3", holds := fun s => s.warnedOrExcused = false },
       { source := src "čl. 29 st. 1", holds := fun s => s.protectedPerson = true ∧ s.protectionLost = false },
       { source := src "čl. 30 st. 1", holds := fun s => s.otherForceFails = false },
       { source := src "čl. 31 st. 1", holds := fun s => s.othersOrMinor = true ∧ s.onlyDefence = false }],
    deontic := .permission fun _ fires => fires = true }

/-- čl. 31 st. 2: no firearm only to prevent a person's escape; exceptions: the only defence against a direct attack or
a danger to life, and the escape of the persons of čl. 30 st. 2 tač. c and d. -/
def escapeBan : Norm Situation Conduct :=
  { source := src "čl. 31 st. 2",
    scope := fun s => s.reason = .onlyEscape,
    exceptions :=
      [{ source := src "čl. 31 st. 2", holds := fun s => s.onlyDefence = true },
       { source := src "čl. 31 st. 2, čl. 30 st. 2 tač. c, d",
         holds := fun s => s.person30c = true ∨ s.person30d = true }],
    deontic := .duty fun _ fires => fires = false }

/-- A vessel that ignored the signal and is getting away. The person aboard is an adult suspected of an offence below the
ten-year threshold, attacks nobody and endangers no life; nobody else is near, orders and other force have failed. -/
def witness : Situation :=
  { onInlandWaterway := true, vesselPursued := true, signalGiven := true, signalUnderstandable := true,
    stopped := false, reason := .onlyEscape, onlyDefence := false, person30c := false, person30d := false,
    warningsWouldFail := true, warnedOrExcused := true, otherForceFails := true, protectedPerson := false,
    protectionLost := false, othersOrMinor := false }

theorem collides (h : Determined [proportionate, necessary] witness) : Collide vesselRight escapeBan witness := by
  have hp : proportionate.Holds witness := h _ (by simp)
  have hn : necessary.Holds witness := h _ (by simp)
  refine ⟨⟨⟨rfl, rfl, rfl, rfl, rfl⟩, ?_⟩, ⟨rfl, ?_⟩, true, rfl, fun h => Bool.noConfusion h⟩
  · intro e he
    simp only [vesselRight, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exact fun h => h hp
    · exact fun h => h hn
    all_goals simp [witness]
  · intro e he
    simp only [escapeBan, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [witness]

/-- The conditions cross: a pursued vessel fired at for another reason falls only under čl. 32 st. 2, a person fleeing on
land only under čl. 31 st. 2. -/
theorem unsettled : ¬ Settled vesselRight escapeBan ∧ ¬ Settled escapeBan vesselRight :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with reason := .another }) ⟨rfl, rfl, rfl, rfl, rfl⟩
      (fun h => Reason.noConfusion h))
    (not_moreSpecific_of (t := { witness with onInlandWaterway := false }) rfl (fun h => Bool.noConfusion h.1))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness vessel: čl. 32 st. 2 gives the officer the right to fire because it did not stop, čl. 31 st. 2 forbids
firing only to prevent the escape. The conflict holds if the use of the firearm there is proportionate (čl. 9 st. 1)
and necessary (čl. 28 st. 1); where it is not, the permission does not apply. -/
theorem conflict (h : Determined [proportionate, necessary] witness) : GenuineConflict vesselRight escapeBan :=
  ⟨witness, collides h, unsettled⟩

/-- No collision for a person of čl. 30 st. 2 tač. c or d. -/
theorem no_collision_30cd (s : Situation) (h : s.person30c = true ∨ s.person30d = true) :
    ¬ Collide vesselRight escapeBan s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl), h⟩

end BihLaw.Findings.Bih0743CrossCheck
