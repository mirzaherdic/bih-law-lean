import BihLaw.Defeasible

/-!
# BIH-3014: founding of a cantonal civil service agency in Kanton Sarajevo: by an act of the Government (Zakon o državnoj službi čl. 67 st. 2) vs by a law of the canton (FBiH Zakon o organizaciji organa uprave čl. 46 st. 1, 47 st. 2; Ustav Kantona Sarajevo čl. 30 st. 2)

Proved here (MH-2092), kind `permission_conflict`.

**A 'kantonalna agencija' of 35/05 čl. 47, or one of the 'druga tijela' of čl. 54?** An agency of čl. 47, at least when it does the work the civil
service law has in mind:
* čl. 67 st. 2 calls it 'kantonalna agencija', the name čl. 47 st. 2 gives to a kind of cantonal administrative organisation;
* its field is that of čl. 67 st. 1: competitions, training and preparation for the exam for the bodies of the Canton, the City and the municipalities.
  Čl. 54 st. 2 item 2 lets a cantonal government found services and other bodies 'za svoje potrebe i potrebe kantonalnih organa uprave i kantonalnih
  upravnih organizacija' only; for the City and the municipalities item 3 names the mayors.
Čl. 54 is written as an exception for a body that works for the Government and the cantonal bodies alone, whatever its name; there nothing collides
(`no_collision_if_only_cantonal`).

Čl. 42 (with čl. 48 st. 1 item 2) describes an agency by tasks 'pretežno privrednog karaktera', which these are not. That does not help the Government's
act: by its tasks the body would then be an institute (čl. 41), and čl. 46 st. 1 has every cantonal administrative organisation founded by the law.

**Is čl. 67 st. 2 itself the law that founds it?** No: it says that the Government may found the agency by its own act. Čl. 46 st. 1 has the law found the
organisation and set its field of work, and names which law, the one on the organisation and field of work of the cantonal bodies. On the other reading,
that a statutory authorisation is enough, nothing collides (`no_collision_if_authorisation_enough`).

The FBiH civil service law (čl. 64 st. 1) has the Federation's Government found the federal Agency. It is a federal law for a federal body and says
nothing on a cantonal one.
-/

namespace BihLaw.Findings.Bih3014

open BihLaw

/-- A body to be founded in Kanton Sarajevo. -/
structure Body where
  /-- It is an agency of the canton for the civil service (civil service law čl. 67 st. 2). -/
  civilServiceAgency : Bool
  /-- It is an administrative organisation of the canton: an institute, a directorate or an agency (35/05 čl. 47 st. 2). -/
  administrativeOrganisation : Bool
  /-- It also works for the bodies of the City and the municipalities, as čl. 67 st. 1 has the federal Agency do. -/
  servesCityAndMunicipalities : Bool
  deriving Repr, DecidableEq

/-- The act that founds the body and sets its field of work. -/
inductive FoundingAct where
  | cantonalLaw
  | governmentAct
  deriving Repr, DecidableEq

/-- Civil service law čl. 67 st. 2: "Vlada svojim aktom može osnovati kantonalnu agenciju za državnu službu." A cantonal agency is an administrative
organisation of the canton (see above), so that is part of the condition. -/
def governmentMayFound : Norm Body FoundingAct :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o državnoj službi u Kantonu Sarajevo",
                gazette := "Službene novine Kantona Sarajevo 31/16, 45/19, 6/25", article := "čl. 67 st. 2" }
    scope := fun b => b.civilServiceAgency = true ∧ b.administrativeOrganisation = true
    deontic := .permission fun _ f => f = .governmentAct }

/-- 35/05 čl. 54 st. 2 item 2 with st. 1: "vlada kantona za svoje potrebe i potrebe kantonalnih organa uprave i kantonalnih upravnih organizacija" founds
'stručne, tehničke i druge zajedničke ili samostalne službe, ili druga tijela'. Taken widely here: every body that works for the cantonal bodies only. -/
def article54 : Exception Body :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 35/05", article := "čl. 54 st. 2 tač. 2" }
    holds := fun b => b.servesCityAndMunicipalities = false }

/-- 35/05 čl. 46 st. 1: "Kantonalni organi uprave i kantonalne upravne organizacije osnivaju se i ukidaju i njihov djelokrug utvrđuje kantonalnim zakonom
o organizaciji i djelokrugu kantonalnih organa uprave i upravnih organizacija, u skladu sa ovim Zakonom i kantonalnim zakonom." Čl. 47 st. 2: "Kantonalne
upravne organizacije su: kantonalni zavodi, kantonalne direkcije i kantonalne agencije." 'U skladu sa … kantonalnim zakonom' is said of the founding law,
so it is no clause giving way. `enough` says which founding acts the article accepts. -/
def foundedByLaw (enough : FoundingAct → Prop) : Norm Body FoundingAct :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 35/05", article := "čl. 46 st. 1, 47 st. 2" }
    scope := fun b => b.administrativeOrganisation = true
    exceptions := [article54]
    deontic := .duty fun _ f => enough f }

/-- Ustav čl. 30 st. 2: "Zakonom Kantona, sukladno načelima i principima organizacije uprave, utvrđuje se ukupna organizacija kantonalne uprave." Which
administrative organisations the canton has is part of its 'ukupna organizacija'. The exception is kept: a body of čl. 54 is founded under those principles. -/
def constitution : Norm Body FoundingAct :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .constitution, act := "Ustav Kantona Sarajevo",
                gazette := "Službene novine Kantona Sarajevo 1/96, 2/96 (ispravka), 3/96 (ispravka), 16/97, 14/00, 4/01, 28/04, 6/13, 31/17",
                article := "čl. 30 st. 2" }
    scope := fun b => b.administrativeOrganisation = true
    exceptions := [article54]
    deontic := .duty fun _ f => f = .cantonalLaw }

/-- The reading taken: only the canton's law. -/
def onlyLaw (f : FoundingAct) : Prop := f = .cantonalLaw

/-- The cantonal agency that takes over the work of čl. 67 st. 1 for the Canton, the City and the municipalities. -/
def witness : Body := ⟨true, true, true⟩

/-- Outside čl. 54 the exception does not hold. -/
theorem not_article54 : ∀ e ∈ [article54], ¬ e.holds witness := by
  intro e he h
  cases List.mem_singleton.mp he
  exact Bool.noConfusion h

/-- Witness: the Government founds by its own act a cantonal agency that runs the competitions and the training for the bodies of the Canton, the City and
the municipalities. Čl. 67 st. 2 allows it. The agency is a cantonal administrative organisation and not a body for the cantonal bodies' own needs, so
35/05 čl. 46 st. 1 has it founded by the canton's law. A federal and a cantonal law, neither giving way: nothing settles the pair. -/
theorem conflict : GenuineConflict governmentMayFound (foundedByLaw onlyLaw) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨rfl, not_article54⟩,
      .governmentAct, rfl, fun h => FoundingAct.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same act collides with the canton's Constitution; the ranks differ, so nothing settles that pair either. -/
theorem conflict_constitution : GenuineConflict governmentMayFound constitution :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨rfl, not_article54⟩,
      .governmentAct, rfl, fun h => FoundingAct.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a body that works for the Government and the cantonal bodies alone is left to čl. 54, and nothing collides. -/
theorem no_collision_if_only_cantonal (enough : FoundingAct → Prop) (b : Body) (h : b.servesCityAndMunicipalities = false) :
    ¬ Collide governmentMayFound (foundedByLaw enough) b :=
  not_collide_of_defeated_right ⟨article54, List.mem_singleton.mpr rfl, h⟩

/-- Control: if an act of the Government on the authority of a cantonal law were enough for čl. 46, nothing would collide. -/
theorem no_collision_if_authorisation_enough (b : Body) :
    ¬ Collide governmentMayFound (foundedByLaw fun _ => True) b :=
  fun ⟨_, _, _, _, hn⟩ => hn trivial

end BihLaw.Findings.Bih3014
