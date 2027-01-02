import BihLaw.Defeasible

/-!
# BIH-4448: a person over 65 whose insured child does not support them, Kanton 10 (rejected)

* N: Kanton 10, Naputak o utvrđivanju prava na obvezno zdravstveno osiguranje osoba koje nisu osigurane po drugoj osnovi (10/25, 2/26). Čl. 3 st. 2, last
  item: 'Uvjerenje područnog ureda Zavoda za zdravstveno osiguranje … da nitko od članova obitelji (sukladno članku 20. Zakona o zdravstvenom osiguranju F BiH)
  nije zdravstveno osiguran po drugoj osnovi.'
* ZZO: FBiH Zakon o zdravstvenom osiguranju (30/97, 7/02, 70/08, 48/11, 36/18, 61/22). Čl. 19 item 13b: insured are 'lica nakon navršenih 65 godina života koja
  imaju prebivalište na teritoriji Federacije, a koja nisu zdravstveno osigurana po drugom osnovu u Bosni i Hercegovini ili drugoj državi'.
* ZZO čl. 20 st. 1: 'članovima porodice osiguranika smatraju se: 1. supružnik …, 3. roditelj (…) ako ih osiguranik izdržava, 4. unuci, braća, sestre, djed i
  baka ako su nesposobni za samostalan život i rad i ako nemaju sredstava za izdržavanje, pa ih osiguranik izdržava.'

**Whose insurance counts.** The item does not say 'family' at large; it takes the bond from ZZO čl. 20, and that article knows a parent as a member of the
insured child's family only 'ako ih osiguranik izdržava'. So the item asks whether someone is insured of whose family the applicant is a member under čl. 20,
that is, whether the applicant is insured through them (ZZO čl. 4, 5 st. 1). An insured daughter who does not support her mother is no such person, and the
institute can certify it. N states its own condition in the law's words: its title and čl. 1 are about persons 'koje nisu osigurane po drugoj osnovi', čl. 9
st. 1 gives the right to those who meet the conditions of N, and čl. 17 st. 2 ends it for those who 'mogu ostvariti po drugoj osnovi'. The item proves that
condition (as in BIH-4478), and the body may take other evidence (čl. 16 st. 4).

Read so, the item is a bar exactly where ZZO item 13b does not reach, and nothing collides in any situation (`not_genuine`). This is an inference, not a
clause: seen from the applicant as if they were the insured, čl. 20 st. 1 item 2 would make any child a member of their family. If the item meant every
insured spouse, child or other relative, the conflict would be genuine (`conflict_if_any_relative`).
-/

namespace BihLaw.Findings.Bih4448

open BihLaw

/-- What the applicant is to the relative in question. -/
inductive Bond where
  | spouse
  | child
  | parent
  | siblingOrGrandparent
  deriving Repr, DecidableEq

/-- A person over 65 who asks for the insurance, with one relative. -/
structure Applicant where
  /-- Completed years of age. -/
  age : Nat
  residentInFederation : Bool
  /-- Insured on a ground of their own, or in another state. -/
  insuredInOwnRight : Bool
  bond : Bond
  relativeInsured : Bool
  relativeSupports : Bool
  /-- Unable to live and work independently and without means (ZZO čl. 20 st. 1 item 4). -/
  incapableWithoutMeans : Bool
  /-- As a child of the relative, permanently unable to work (ZZO čl. 22 st. 4, 5). -/
  unableToWork : Bool
  deriving Repr

/-- ZZO čl. 20 st. 1: the applicant is a member of the relative's family. A child over 65 (item 2) is insured through
a parent only if permanently unable to work (čl. 22 st. 4, 5). -/
def MemberOfFamily (p : Applicant) : Prop :=
  match p.bond with
  | .spouse => True
  | .child => p.unableToWork = true
  | .parent => p.relativeSupports = true
  | .siblingOrGrandparent => p.incapableWithoutMeans = true ∧ p.relativeSupports = true

/-- Insured through the relative (ZZO čl. 4, 5 st. 1). -/
def InsuredThroughRelative (p : Applicant) : Prop := p.relativeInsured = true ∧ MemberOfFamily p

structure Decision where
  grants : Bool
  deriving Repr

/-- ZZO čl. 19 item 13b (quoted above). Conditions: 65 completed, residence in the Federation, not insured on another ground, a family member's insurance among
them. Compliant: the insurance is granted. -/
def insuredByLaw : Norm Applicant Decision :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju"
        gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article := "čl. 19 tač. 13b" }
    scope := fun p => 65 ≤ p.age ∧ p.residentInFederation = true ∧ p.insuredInOwnRight = false ∧ ¬ InsuredThroughRelative p
    deontic := .duty fun _ d => d.grants = true }

/-- N čl. 3 st. 2, last item (quoted above), as a bar: the certificate cannot be given where a relative is insured of whose family the applicant is a member
under ZZO čl. 20. Compliant: the insurance is not granted. -/
def certificateBar : Norm Applicant Decision :=
  { source :=
      { jurisdiction := .canton "10", rank := .bylaw
        act := "Naputak o utvrđivanju prava na obvezno zdravstveno osiguranje osoba koje nisu osigurane po drugoj osnovi u Hercegbosanskoj županiji"
        gazette := "Narodne novine Hercegbosanske županije 10/25, 2/26", article := "čl. 3 st. 2" }
    enacted := 20251127
    scope := fun p => InsuredThroughRelative p
    deontic := .duty fun _ d => d.grants = false }

/-- No situation falls under both. -/
theorem not_collide (p : Applicant) : ¬ Collide certificateBar insuredByLaw p :=
  fun ⟨ha, hb, _⟩ => hb.1.2.2.2 ha.1

theorem not_genuine : ¬ GenuineConflict certificateBar insuredByLaw :=
  fun ⟨p, hc, _⟩ => not_collide p hc

/-- A widow of 70 in Livno without a pension; her employed daughter is insured and does not support her. -/
def widow : Applicant :=
  { age := 70, residentInFederation := true, insuredInOwnRight := false, bond := .parent, relativeInsured := true, relativeSupports := false
    incapableWithoutMeans := false, unableToWork := false }

/-- The law insures her, and the item does not bar her. -/
theorem widow_insured : insuredByLaw.applies widow ∧ ¬ certificateBar.applies widow :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, fun h => Bool.noConfusion h.2⟩, fun h => Bool.noConfusion h.1.2⟩

/-! ## Control: the reading not taken -/

/-- The item if every insured relative counted, whether or not they support the applicant. -/
def anyRelativeBar : Norm Applicant Decision :=
  { certificateBar with scope := fun p => p.relativeInsured = true }

/-- Then the conflict would be genuine: the widow is insured by the law and shut out by the instruction. -/
theorem conflict_if_any_relative : GenuineConflict anyRelativeBar insuredByLaw :=
  ⟨widow, ⟨Norm.applies_of_no_exceptions rfl rfl, widow_insured.1, fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4448
