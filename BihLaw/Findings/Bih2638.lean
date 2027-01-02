import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2638: appeal of a police officer of the institutions of BiH against an internal transfer: does not postpone it (PS čl. 64 st. 5) vs postpones every decision but a suspension (PS čl. 121 st. 5). Rejected

Formalized in MH-1922.

Zakon o policijskim službenicima Bosne i Hercegovine (Službeni glasnik BiH 27/04, 63/04, 5/06, 33/06, 58/06, 15/08, 63/08, 35/09, 7/12; the Parliamentary Assembly's unofficial consolidated text; "PS"):
* čl. 64 st. 5: 'Na dobijenu naredbu o internom premještaju, policijski službenik može podnijeti žalbu Odboru za žalbe policijskih službenika u roku od osam dana po prijemu naredbe. Žalba ne odgađa izvršenje rješenja o internom
  premještaju.'
* čl. 121 st. 5: 'Žalba podnesena Odboru za žalbe policijskih službenika odgađa izvršenje odluke policijskog tijela, osim žalbe na odluku o suspenziji.'
* čl. 112 st. 5 says of the suspension too: 'Žalba ne odgađa izvršenje odluke.'

History (27/04 and 35/09, Word copies of the Ministry of Security).
* 27/04 čl. 121 st. 6 had the opposite general rule: 'Žalba podnesena Policijskom odboru ne odgađa izvršenje odluke ukoliko nije drugačije propisano ovim zakonom.' The sentence of čl. 64 st. 5 is of 27/04 and repeated it.
* 35/09 čl. 19 wrote čl. 121 anew and turned the general rule round. The same law amended čl. 64 st. 5 (35/09 čl. 11: the name of the body) and left its second sentence.

Reading taken: čl. 64 st. 5 is the narrower rule of the same act and prevails (*lex specialis*). If čl. 121 st. 5 prevailed, the sentence the legislator had before it in 35/09 would never apply, while čl. 121 st. 5 keeps all
other decisions. An inference: the exception of čl. 121 st. 5 names the suspension only, and the other reading, that this list is closed, is a control (`conflict_if_exception_closed`).
-/

namespace BihLaw.Findings.Bih2638

open BihLaw

/-- A decision of a police body that an officer has appealed against to the Appeals Board. -/
inductive Decision where
  | internalTransfer
  | suspension
  /-- dismissal, appraisal and the other decisions on status -/
  | otherOnStatus
  deriving DecidableEq, Repr

/-- What the head does while the appeal is pending. -/
inductive Conduct where
  | carriesOut
  | waits
  deriving DecidableEq, Repr

def lawAct : String := "Zakon o policijskim službenicima Bosne i Hercegovine"

def psSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := lawAct,
    gazette := "Službeni glasnik BiH 27/04, 63/04, 5/06, 33/06, 58/06, 15/08, 63/08, 35/09, 7/12", article }

/-- PS čl. 64 st. 5 (quoted above).

Conditions: an appeal to the Board (the situation type) against an order of internal transfer. Compliant: the transfer is carried out (čl. 64 st. 6: the officer must comply with the order). -/
def transfer : Norm Decision Conduct :=
  { source := psSource "čl. 64 st. 5"
    scope := fun d => d = .internalTransfer
    deontic := .duty fun _ c => c = .carriesOut }

/-- PS čl. 121 st. 5 (quoted above).

Conditions: an appeal to the Board (the situation type) against a decision of the police body. Exception: 'osim žalbe na odluku o suspenziji'. Compliant: the decision is not carried out. -/
def general : Norm Decision Conduct :=
  { source := psSource "čl. 121 st. 5"
    scope := fun _ => True
    exceptions := [{ source := psSource "čl. 121 st. 5", holds := fun d => d = .suspension }]
    deontic := .duty fun _ c => c = .waits }

/-- The literal collision, for every appeal against a transfer. -/
theorem collide : Collide transfer general .internalTransfer :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨trivial, fun _ he hh => by cases List.mem_singleton.1 he; exact Decision.noConfusion hh⟩,
    fun _ ⟨h₁, h₂⟩ => Conduct.noConfusion (h₁.symm.trans h₂)⟩

/-- The rule on transfers is strictly narrower than the general one of the same act, and no clause orders them the other way: it prevails. -/
theorem settled : Settled transfer general :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, .suspension, trivial, fun h => Decision.noConfusion h⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict transfer general :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

/-- The general rule keeps its field. -/
theorem general_keeps_field : general.applies .otherOnStatus :=
  ⟨trivial, fun _ he hh => by cases List.mem_singleton.1 he; exact Decision.noConfusion hh⟩

/-- Control, the reading not taken: the single exception of čl. 121 st. 5 is closed, so it overrides what the act says elsewhere. -/
def generalClosed : Norm Decision Conduct :=
  { general with overrides := fun src => src.act = lawAct }

/-- Then *specialis* and the closed exception point opposite ways and the conflict would be genuine. -/
theorem conflict_if_exception_closed : GenuineConflict transfer generalClosed :=
  ⟨.internalTransfer, collide,
    fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩),
    fun h => h.2 .specialis ⟨rfl, rfl, fun _ _ => trivial, .suspension, trivial, fun h => Decision.noConfusion h⟩⟩

end BihLaw.Findings.Bih2638
