import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3476: a true fact from another's private or family life: its truth is not to be proved (čl. 208b st. 4) vs no offence if the person proves it (čl. 208g)

Krivični zakonik Republike Srpske (64/17 with every amendment to 78/26 applied in `corpus/`; no official consolidated text). Formalized in MH-2465.

The law: 'Ko iznosi ili pronosi štogod iz ličnog ili porodičnog života nekog lica što može škoditi njegovoj časti ili ugledu, a što nije, niti može predstavljati činjenice koje su od opravdanog
interesa, kazniće se …' (čl. 208b st. 1). 'Istinitost ili neistinitost onog što se iznosi ili pronosi iz ličnog ili porodičnog života nekog lica ne dokazuje se.' (st. 4).
'Nema krivičnog djela iz čl. 208a. i 208b. ovog zakonika ako se radi o iznošenju nečeg neistinitog u naučnom … djelu, …, ili ako lice dokaže istinitost svog tvrđenja, ili da je imalo osnovanog
razloga da povjeruje u istinitost onoga što je iznosilo ili pronosilo.' (čl. 208g). All were added by one law (73/23).

Modelling choices.
* **What each says of proof.** Čl. 208g gives the accused a defence they can use only by proving the truth, so it allows that proof. St. 4 says the truth 'ne dokazuje se': it is not proved, by
  anybody. If it only meant that the prosecution need not prove falsity, nothing would collide: `no_collision_if_only_no_burden`. Not taken: it speaks of truth as well as untruth.
* **Specialty.** Čl. 208g lists two offences, 'čl. 208a. i 208b.'. They are different facts and are compared one by one: for čl. 208b the two rules have the same conditions, and neither is special.
  Compared whole, čl. 208g would be wider and st. 4 would prevail: `settled_if_compared_whole`. Then the reference to čl. 208b would keep only the other grounds, and a person who had good reason
  to believe a fact true would go free where one who can prove it true would not. This is the main doubt; the words do not exclude that reading.
* **Proof of truth for defamation only.** If the ground of proved truth were meant for čl. 208a alone, nothing would collide: `no_collision_if_truth_only_for_defamation`. Not taken: one list of grounds follows
  one reference to both articles.
* A person charged under čl. 208b is the situation; whether the fact can harm honour or is of justified interest is not decided, since proof is offered before the judgment.
* St. 4 as a ban on using what čl. 208g gives (`docs/method/conflicts.md`): no other ban of the code shows that such a ban reaches an express permission, so it does not settle the pair.
* Priority: one act, so posterior orders nothing; neither provision gives way to the other.
-/

namespace BihLaw.Findings.Bih3476

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- The offence charged: defamation (čl. 208a) or spreading personal and family matters (čl. 208b). -/
inductive Charge where
  | defamation
  | privateLife
  deriving DecidableEq, Repr

/-- Criminal proceedings against a person who spread something about another. -/
structure Case where
  charge : Charge
  deriving DecidableEq, Repr

/-- Conduct in the proceedings. -/
inductive Step where
  /-- The accused proves that what they said is true. -/
  | proveTruth
  /-- Truth and untruth are left out of the proof. -/
  | leaveOut
  deriving DecidableEq, Repr

/-- Čl. 208g, quoted above, as to čl. 208b. Condition encoded: the person is charged under čl. 208b. They may prove the truth, and then there is no offence. -/
def truthDefence : Norm Case Step :=
  { source := kzSource "čl. 208g"
    scope := fun s => s.charge = .privateLife
    deontic := .permission fun _ c => c = .proveTruth }

/-- Čl. 208b st. 4, quoted above. Condition encoded: proceedings about something from another's personal or family life, under čl. 208b. The truth is not proved. -/
def noProof : Norm Case Step :=
  { source := kzSource "čl. 208b st. 4"
    scope := fun s => s.charge = .privateLife
    deontic := .duty fun _ c => c ≠ .proveTruth }

/-- Witness: a person is charged with telling a true and harmful fact from a neighbour's family life, and offers to prove it. -/
def witness : Case := { charge := .privateLife }

/-- The witness in words: charged under čl. 208b, the person offers proof that the fact is true. Čl. 208g names čl. 208b and lets them prove it, with the effect that there is no offence;
čl. 208b st. 4 forbids that proof. -/
theorem conflict : GenuineConflict truthDefence noProof :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, .proveTruth, rfl, fun h => h rfl⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings not taken -/

/-- Čl. 208g compared whole: it holds for both offences. -/
def truthDefenceWhole : Norm Case Step :=
  { truthDefence with scope := fun s => s.charge = .defamation ∨ s.charge = .privateLife }

/-- Then st. 4 is the special rule and prevails. -/
theorem settled_if_compared_whole : Settled noProof truthDefenceWhole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inr h, { charge := .defamation }, Or.inl rfl, fun h => Charge.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The ground of proved truth meant for defamation only. -/
def truthDefenceDefamation : Norm Case Step :=
  { truthDefence with scope := fun s => s.charge = .defamation }

theorem no_collision_if_truth_only_for_defamation (s : Case) : ¬ Collide truthDefenceDefamation noProof s :=
  fun ⟨h, g, _⟩ => Charge.noConfusion (h.1.symm.trans g.1)

/-- St. 4 as a mere release from proving: every step complies. -/
def noBurden : Norm Case Step := { noProof with deontic := .duty fun _ _ => True }

theorem no_collision_if_only_no_burden (s : Case) : ¬ Collide truthDefence noBurden s :=
  fun ⟨_, _, _, _, hn⟩ => hn trivial

end BihLaw.Findings.Bih3476
