import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0785, cross-check (MH-1135)

Second formalization, written without reading `BihLaw.Findings.Bih0785` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1135 and the text in `corpus/` of the Okvirni zakon o osnovnom i
srednjem obrazovanju u BiH (18/03, "OZ") and the Zakon o odgoju i obrazovanju u osnovnoj školi of Županija
Zapadnohercegovačka (20/17, 11/24, "ZOŠ").

The OZ binds the canton: čl. 1 st. 16 obliges the education authorities of the cantons and the schools to "primjenjivati
i poštivati principe i norme utvrđene ovim zakonom", and čl. 59 st. 3 has cantonal laws brought into line with it. No
clause of either act lets the cantonal rule prevail; the two are of different legal orders.

**The structures.** OZ čl. 51 st. 3 names four: school staff, founder, local community, parents, represented equally.
ZOŠ čl. 93 st. 3 gives one seat to the Government, one to the founder, two to the teachers' council, one to the
parents. Under ZOŠ čl. 15 st. 1 the founder is the cantonal Assembly or a municipal or city council. Where a
municipality founds the school its representative might also be taken to speak for the local community, so the witness
is a school the canton founded: there no seat can be the local community's.
-/

namespace BihLaw.Findings.Bih0785CrossCheck

open BihLaw

/-- Who founded the public school (ZOŠ čl. 15 st. 1). -/
inductive Founder where
  | canton
  | municipality
  deriving DecidableEq, Repr

structure Situation where
  /-- a private primary school; its board is regulated by ZOŠ čl. 93 st. 8 -/
  privateSchool : Bool
  founder : Founder
  deriving DecidableEq, Repr

/-- The school board: how many members represent each body. -/
structure Conduct where
  government : Nat
  founder : Nat
  staff : Nat
  localCommunity : Nat
  parents : Nat
  /-- members who represent nobody named here -/
  others : Nat
  deriving DecidableEq, Repr

/-- The members who can count for the local community, on the reading kindest to the canton: its own, and the founder's
where the founder is the municipality or city. -/
def forLocalCommunity (s : Situation) (c : Conduct) : Nat :=
  c.localCommunity + if s.founder = .municipality then c.founder else 0

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 18/03", article }

def zzh (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o odgoju i obrazovanju u osnovnoj školi"
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24", article }

/-- OZ čl. 51 st. 3: "Članovi školskog odbora biraju se iz reda osoblja škole, osnivača škole, lokalne zajednice i
roditelja, u skladu sa zakonom propisanom procedurom, a po principu ravnopravne zastupljenosti predstavnika navedenih
struktura". It covers every school (st. 1: "Svaka škola ima školski odbor"). The law of the canton regulates the
procedure, not which structures sit. Only the least the words demand is encoded: each structure has a representative.
Whether 'ravnopravna' also means equal numbers is left to `conflict_equal_numbers`. -/
def fourStructures : Norm Situation Conduct :=
  { source := okvirni "čl. 51 st. 3"
    enacted := 20030701
    scope := fun _ => True
    deontic := .duty fun s c =>
      1 ≤ c.staff ∧ 1 ≤ c.founder ∧ 1 ≤ forLocalCommunity s c ∧ 1 ≤ c.parents }

/-- The same article with 'ravnopravna zastupljenost' read as equal numbers for staff and parents too. -/
def equalNumbers : Norm Situation Conduct :=
  { fourStructures with deontic := .duty fun _ c => 1 ≤ c.staff ∧ c.staff = c.parents }

/-- ZOŠ čl. 93 st. 1: "Školski odbor osnovne škole ima pet članova"; st. 3: "a) jedan član – predstavnik Vlade b) jedan
član – predstavnik osnivača c) dva člana – predstavnici učiteljskog vijeća d) jedan član – predstavnik roditelja učenika
škole". St. 8 has its own rule for private schools. -/
def fiveMembers : Norm Situation Conduct :=
  { source := zzh "čl. 93 st. 1, 3"
    enacted := 20171124
    scope := fun s => s.privateSchool = false
    deontic := .duty fun _ c =>
      c.government + c.founder + c.staff + c.localCommunity + c.parents + c.others = 5 ∧
      c.government = 1 ∧ c.founder = 1 ∧ c.staff = 2 ∧ c.parents = 1 }

/-- A public primary school founded by the cantonal Assembly. -/
def witness : Situation := { privateSchool := false, founder := .canton }

/-- Witness: the board of a public primary school the canton founded. The five seats of the ZOŠ are all taken by the
Government, the founder, the teachers' council and the parents, so the local community has none; the OZ requires that
it be represented. -/
theorem conflict : GenuineConflict fourStructures fiveMembers := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by simp [fourStructures, fiveMembers, okvirni, zzh]) id id⟩
  intro c ⟨⟨_, _, hl, _⟩, ⟨hsum, hg, hf, hs, hp⟩⟩
  simp [forLocalCommunity, witness] at hl
  omega

/-- (Noted after the comparison: MH-489 rejected this reading for these words; `conflict` does not use it.)
On the reading as equal numbers the rules collide for every public school, whoever founded it: two members for the
staff, one for the parents. -/
theorem conflict_equal_numbers {s : Situation} (h : s.privateSchool = false) :
    GenuineConflictAt equalNumbers fiveMembers s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl h, ?_⟩,
    unsettled_of_order_ne (by simp [equalNumbers, fourStructures, fiveMembers, okvirni, zzh]) id id⟩
  intro c ⟨⟨_, he⟩, ⟨_, _, _, hs, hp⟩⟩
  omega

end BihLaw.Findings.Bih0785CrossCheck
