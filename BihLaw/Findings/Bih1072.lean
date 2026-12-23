import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1072: who adopts the rules on assessing secondary-school teachers: the Ministry (SBK Zakon o srednjoj školi čl. 90 st. 3) vs the Government of the canton on the Ministry's proposal (SBK Zakon o predškolskom odgoju i obrazovanju čl. 48 st. 1)

Formalized in MH-920.

Zakon o srednjoj školi (SS; Službene novine Srednjobosanskog kantona 11/01, 17/04; the amending law 15/12 is not in corpus):
* čl. 90 st. 3: 'Postupak ocjenjivanja rada nastavnika, stručnih saradnika i saradnika u srednjoj školi, ocjene rada, stjecanje
  zvanja na osnovu ocjenjivanja i vođenja dokumentacije o njihovom radu, bliže se uređuju propisima koje donosi Ministarstvo.'
  Čl. 117 orders the Ministry to adopt them.

Zakon o predškolskom odgoju i obrazovanju (PO; Službene novine Srednjobosanskog kantona 10/17, 11/21; čl. 48 is text of 10/17):
* čl. 48 st. 1: 'Rad zaposlenika ocjenjuje se na osnovu Pravilnika o ocjenjivanju i napredovanju odgajatelja i stručnih saradnika u
  predškolskim ustanovama te učitelja, nastavnika / profesora i stručnih saradnika u osnovnim i srednjim školama, koji donosi
  Vlada Kantona na prijedlog Ministarstva.'
* čl. 48 st. 2: 'Sastavni dio Pravilnika iz stava (1) ovoga člana jesu elementi ocjenjivanja kojima se definiše napredovanje …'

**The reading that decides it** (`Reading`).
* `.competence` (taken): čl. 48 st. 1 names the body that adopts the rulebook, for all the staff the rulebook covers. 'Koji donosi
  Vlada Kantona na prijedlog Ministarstva' is the formula by which PO gives every rule-making power of the Government (čl. 17 st. 2,
  čl. 47 st. 3, čl. 49 st. 3), st. 2 lays down what the rulebook must contain, and its subject includes 'nastavnika / profesora i
  stručnih saradnika u … srednjim školama' in so many words.
* `.preschoolOnly`: PO governs preschool education (čl. 1); the words on schools only repeat a rulebook's title and give the
  Government power over the assessment of preschool staff alone. Then nothing collides (`no_collision_preschoolOnly`).

Modelling choices.
* Situation: rules on the assessment and advancement of one group of staff are adopted. The staff are teachers and expert associates,
  whom both provisions name. SS čl. 90 st. 3 also covers 'saradnici', whom PO does not; they are left out of the situation type, for
  both norms alike. Counted in, SS would not be strictly narrower, and only *posterior* would order the pair.
* The unit is the staff whose assessment is regulated, not the document: by its matter SS čl. 90 st. 3 (secondary schools) lies within
  PO čl. 48 st. 1 (preschools, primary and secondary schools).
* Conduct: who adopts the rules and on whose proposal. One act has one adopting body.
* Priority: one legal order and rank. PO is later (in force 16 August 2017), SS is special: the rules point in opposite directions
  (`unsettled_specialis_posterior`). Neither act names the other, and PO čl. 79 repeals only the preschool law of 2001.
-/

namespace BihLaw.Findings.Bih1072

/-- The staff whose assessment is regulated (teachers and expert associates of one kind of institution). -/
inductive Staff where
  | preschool
  | primarySchool
  | secondarySchool
  deriving Repr, DecidableEq

inductive Body where
  | ministry
  | government
  | other
  deriving Repr, DecidableEq

/-- The act adopting the rules: who adopts it and on whose proposal. -/
structure Act where
  adoptedBy : Body
  proposedBy : Body
  deriving Repr, DecidableEq

/-- Two readings of PO čl. 48 st. 1. -/
inductive Reading where
  /-- It names the adopting body for all the staff the rulebook covers. -/
  | competence
  /-- It names it for the preschool staff only. -/
  | preschoolOnly
  deriving Repr, DecidableEq

/-- SS čl. 90 st. 3 (quoted above). Condition encoded: secondary-school staff. Compliant: the Ministry adopts the rules. In force
1 September 2001 (čl. 127, the eighth day after 24 August 2001). -/
def byMinistry : Norm Staff Act :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o srednjoj školi",
        gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article := "čl. 90 st. 3" }
    enacted := 20010901
    scope := fun s => s = .secondarySchool
    deontic := .duty fun _ a => a.adoptedBy = .ministry }

/-- PO čl. 48 st. 1 (quoted above). Condition encoded: staff of preschools, primary or secondary schools (all of `Staff`); on the
reading `.preschoolOnly`, of preschools. Compliant: the Government adopts the rules on the Ministry's proposal. In force
16 August 2017 (čl. 80). -/
def byGovernment (r : Reading) : Norm Staff Act :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju",
        gazette := "Službene novine Srednjobosanskog kantona 10/17, 11/21", article := "čl. 48 st. 1" }
    enacted := 20170816
    scope := fun s => r = .preschoolOnly → s = .preschool
    deontic := .duty fun _ a => a.adoptedBy = .government ∧ a.proposedBy = .ministry }

theorem collide : Collide byMinistry (byGovernment .competence) .secondarySchool :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl (fun h => Reading.noConfusion h),
    fun _ ⟨h1, h2, _⟩ => Body.noConfusion (h1.symm.trans h2)⟩

/-- The witness in words: the rules on assessing teachers of secondary schools are to be adopted anew in 2027. Adopted by the
Ministry they break PO čl. 48 st. 1, adopted by the Government they break SS čl. 90 st. 3. The earlier law is the special one, the
later the general one: no rule decides. -/
theorem conflict : GenuineConflict byMinistry (byGovernment .competence) :=
  ⟨.secondarySchool, collide,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ _ h => Reading.noConfusion h, .preschool, fun h => Reading.noConfusion h,
        fun h => Staff.noConfusion h⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- On the reading not taken nothing collides anywhere. -/
theorem no_collision_preschoolOnly (s : Staff) : ¬ Collide byMinistry (byGovernment .preschoolOnly) s := by
  intro ⟨⟨h1, _⟩, ⟨h2, _⟩, _⟩
  have h1' : s = .secondarySchool := h1
  have h2' : s = .preschool := h2 rfl
  exact Staff.noConfusion (h1'.symm.trans h2')

/-- Control: on rules for preschool staff the school law says nothing. -/
theorem no_collision_preschool_staff (r : Reading) : ¬ Collide byMinistry (byGovernment r) .preschool :=
  fun ⟨⟨h, _⟩, _⟩ => Staff.noConfusion h

end BihLaw.Findings.Bih1072
