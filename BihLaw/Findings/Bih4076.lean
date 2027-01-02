import BihLaw.Defeasible

/-!
# BIH-4076: expert bodies of a health institution: may be set up (Brčko Zakon o zdravstvenoj zaštiti čl. 70, 90) vs a fine for not setting them up (čl. 176 st. 1 tač. v)

Formalized in MH-3550.

* Čl. 70: 'Zdravstvena ustanova može uspostaviti stručna tijela.'
* Čl. 90 st. 1: 'U zdravstvenoj ustanovi mogu se uspostaviti sljedeća stručna tijela: a) stručno vijeće; b) etički odbor; c) komisija za lijekove i d) komisija za unapređenje kvaliteta rada.' St. 4: several institutions may have them in common.
* Čl. 176 st. 1 tač. v: 'Novčanom kaznom do 15.000 KM kaznit će se zdravstvena ustanova za prekršaj ako: … ne formira stručna tijela (članovi 91, 92, 93 i 94)'.
* Čl. 91 to 94 say what each body is and does. None orders an institution to set it up.

**'Može' is read as a choice.** The act uses the word so for the organs: 'Upravni odbor javne zdravstvene ustanove sastoji se od pet članova', but 'Privatna zdravstvena ustanova može imati upravni odbor' (čl. 71 st. 1, 2). An inference. Read as a mere power, with the duty presupposed by the fine,
čl. 70 and 90 leave nothing open and nothing collides (`no_collision_if_power_only`).

**The bracket of the fine** names the articles breached, as in the other points. In BIH-0166 and BIH-1872 (rejected) such a bracket sent to an article with a duty of its own, which bounded the fine and left it a use. Here čl. 91 to 94 have no duty to set up a body, so the bracket cannot bound the fine
without emptying it.

**Other readings that remove the conflict**, not in the text: the fine reaches only an institution whose statute or founding act provides for the bodies (čl. 58 tač. j, 90 st. 2), or one that needs an ethics committee because it carries out trials (čl. 36 st. 11): `no_collision_if_only_where_required`.

**Priority.** One act; both provisions concern every health institution, public or private (čl. 2 tač. b), so neither is special.
-/

namespace BihLaw.Findings.Bih4076

open BihLaw

/-- A health institution of the District. -/
structure Institution where
  /-- a health institution in the sense of čl. 2 tač. b, and not a private practice (tač. c) -/
  healthInstitution : Bool
  /-- its statute or founding act provides for the bodies, or it carries out trials that an ethics committee must approve -/
  otherwiseRequired : Bool
  deriving Repr

/-- The bodies it has, alone or in common with others (čl. 90 st. 4). -/
structure Bodies where
  expertCouncil : Bool
  ethicsCommittee : Bool
  medicinesCommittee : Bool
  qualityCommittee : Bool
  deriving DecidableEq, Repr

def none : Bodies := ⟨false, false, false, false⟩
def all : Bodies := ⟨true, true, true, true⟩

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 5/23 (prečišćeni tekst), 7/23, 31/24, 38/26", article }

/-- Čl. 70 and 90 st. 1 (quoted above). Condition: a health institution. Allowed: any of the bodies, or none. -/
def mayEstablish : Norm Institution Bodies :=
  { source := src "čl. 70, čl. 90 st. 1"
    scope := fun s => s.healthInstitution = true
    deontic := .permission fun _ _ => True }

/-- Čl. 176 st. 1 tač. v (quoted above). Condition: a health institution. Compliant, that is not punished: having the bodies of čl. 91 to 94. -/
def finedIfMissing : Norm Institution Bodies :=
  { source := src "čl. 176 st. 1 tač. v"
    scope := fun s => s.healthInstitution = true
    deontic := .duty fun _ c => c = all }

/-- A small private clinic whose acts do not provide for the bodies and which carries out no trials. -/
def witness : Institution := { healthInstitution := true, otherwiseRequired := false }

/-- The witness has set up no expert body. Čl. 70 and 90 leave that to it; čl. 176 st. 1 tač. v fines it for the omission. -/
theorem conflict : GenuineConflict mayEstablish finedIfMissing :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, none, trivial, by intro h; exact absurd h (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same if the fine is only for an institution that has none of the bodies. -/
theorem conflict_if_one_body_enough :
    GenuineConflict mayEstablish { finedIfMissing with deontic := .duty fun _ c => c ≠ none } :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, none, trivial, fun h => h rfl⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: if 'može' only gives the power to set the bodies up and says nothing on leaving them out, nothing collides. -/
theorem no_collision_if_power_only (s : Institution) :
    ¬ Collide { mayEstablish with deontic := .permission fun _ c => c = all } finedIfMissing s :=
  fun ⟨_, _, _, hp, hn⟩ => hn hp

/-- Control: if the fine is only for an institution that another act or rule obliges to have the bodies, and the choice is for the others, nothing collides. -/
theorem no_collision_if_only_where_required (s : Institution) :
    ¬ Collide { mayEstablish with scope := fun s => s.healthInstitution = true ∧ s.otherwiseRequired = false }
      { finedIfMissing with scope := fun s => s.healthInstitution = true ∧ s.otherwiseRequired = true } s :=
  fun h => Bool.noConfusion (h.1.1.2.symm.trans h.2.1.1.2)

end BihLaw.Findings.Bih4076
