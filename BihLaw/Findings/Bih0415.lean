import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0415: the federal minister may order an administration within the ministry to carry out particular tasks (Zakon o organizaciji organa uprave čl. 44 st. 2 tač. 4) vs the minister's supervision of the Federal Police Administration excludes the execution of its operational tasks (Zakon o unutrašnjim poslovima FBiH čl. 64 st. 1)

Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 35/05)
and Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine (Službene novine Federacije BiH 81/14),
both as published. Rejected candidate, proved here (MH-523).

The Federal Police Administration is a federal administration within the Federal Ministry of Internal
Affairs (81/14 čl. 2), so ZOOU čl. 43 and 44 reach it: in supervising an administration within his
ministry the federal minister may 'odredi izvršenje pojedinih zadataka iz nadležnosti uprave … i rokove za
njihovo izvršenje' (čl. 44 st. 2 tač. 4). 81/14 čl. 64 st. 1 gives the minister the same supervision over
the Police Administration 'u pitanjima iz stava (2) ovog člana, osim izvršenja operativnih zadataka Uprave
policije', and its st. 2 tač. 4 repeats the power to order tasks.

Read as excluding the minister from ordering how and when operational tasks are carried out, 81/14 čl. 64
st. 1 forbids what ZOOU čl. 44 st. 2 tač. 4 allows for an operational task of the Police Administration
(`collide`). That collision is settled: both are laws of the Federation, 81/14 is the later act (in force
11 October 2014; the ZOOU on 28 June 2005) and the narrower one (only the Police Administration and only
its operational tasks), so *lex posterior* and *lex specialis* both decide for 81/14 and nothing points
back (`settled`). ZOOU čl. 44 st. 2 tač. 5 itself expects other powers to come 'posebnim zakonom'. Read
only as keeping the minister's supervision out of the operational work while it is done, with the power of
st. 2 tač. 4 intact, 81/14 forbids nothing here and there is no collision at all. On neither reading is
there a genuine conflict (`not_genuine`).

Modelling choices. The situation type is a task within the competence of a federal administration in the
composition of a federal ministry. Conduct: whether the minister orders its execution (and a deadline).
-/

namespace BihLaw.Findings.Bih0415

/-- A task within the competence of a federal administration in the composition of a federal ministry. -/
structure Case where
  /-- The administration is the Federal Police Administration (81/14 čl. 2). -/
  policeAdministration : Bool
  /-- The task is an operational task of that administration ('operativnih zadataka', 81/14 čl. 64 st. 1). -/
  operational : Bool
  deriving Repr

def zoouSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05", article }

def zupSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o unutrašnjim poslovima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 81/14", article }

/-- ZOOU čl. 44 st. 2 tač. 4: "U vršenju upravnog nadzora iz stava 1. ovog člana nad radom uprave i radom
upravne organizacije koje se nalaze u sastavu federalnog ministarstva, federalni ministar ima sljedeća
ovlaštenja: … 4) da odredi izvršenje pojedinih zadataka iz nadležnosti uprave, odnosno upravne
organizacije i rokove za njihovo izvršenje;"

Conditions encoded: a task of an administration within a federal ministry (every `Case`). Allowed: the
minister orders its execution. In force on 28 June 2005 (čl. 156). -/
def ordersTasks : Norm Case Bool :=
  { source := zoouSource "čl. 44 st. 2 tač. 4"
    enacted := 20050628
    scope := fun _ => True
    deontic := .permission fun _ c => c = true }

/-- 81/14 čl. 64 st. 1, on the wide reading of its exception: "Uprava policije samostalno obavlja poslove
iz svoje nadležnosti utvrđene ovim zakonom, a ministar donosi podzakonske propise za provođenje federalnih
zakona iz nadležnosti Uprave policije i vrši upravni nadzor nad radom Uprave policije u pitanjima iz stava
(2) ovog člana, osim izvršenja operativnih zadataka Uprave policije."

Conditions encoded: an operational task of the Police Administration. Compliant: the minister does not
order its execution. In force on 11 October 2014 (čl. 103). -/
def noOperationalOrders : Norm Case Bool :=
  { source := zupSource "čl. 64 st. 1 (its exception read as a prohibition)"
    enacted := 20141011
    scope := fun s => s.policeAdministration = true ∧ s.operational = true
    deontic := .duty fun _ c => c = false }

/-- An operational task of the Police Administration. -/
def witness : Case := { policeAdministration := true, operational := true }

/-- A task of another administration within a federal ministry. -/
def otherAdministration : Case := { policeAdministration := false, operational := true }

theorem collide : Collide ordersTasks noOperationalOrders witness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    true, rfl, fun h => Bool.noConfusion h⟩

/-- 81/14 čl. 64 st. 1 is strictly narrower. -/
theorem more_specific : MoreSpecific noOperationalOrders ordersTasks :=
  ⟨fun _ _ => trivial, ⟨otherAdministration, trivial, fun h => Bool.noConfusion h.1⟩⟩

/-- Same legal order and rank; 81/14 is the later act and the narrower norm, and nothing points to the
ZOOU: the collision is settled for 81/14. The rejection of BIH-0415, proved. -/
theorem settled : Settled noOperationalOrders ordersTasks := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have h := hp.2.2.1 otherAdministration trivial
    exact Bool.noConfusion h.1
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- *Lex specialis* points the same way. -/
theorem prevails_specialis : PrevailsBy .specialis noOperationalOrders ordersTasks :=
  ⟨rfl, rfl, more_specific⟩

theorem not_genuine : ∀ s, ¬ GenuineConflictAt ordersTasks noOperationalOrders s :=
  fun _ => not_genuine_of_settled (.inr settled)

end BihLaw.Findings.Bih0415
