import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1451: who founds municipal and city administrative organisations, the council (FBiH 35/05 čl. 49 st. 4, 50 st. 3) or the mayor (ZOTU čl. 46 st. 4, 45 st. 3)

Formalized in MH-1043.

Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 35/05; "35/05"):
* čl. 49 st. 4: 'Općinski organi uprave i općinske upravne organizacije osnivaju se i ukidaju i njihov djelokrug utvrđuje odlukom općinskog
  vijeća o organizaciji i djelokrugu općinskih organa uprave i upravnih organizacija u skladu sa ovim Zakonom i odgovarajućim zakonom
  kantona.' Čl. 50 st. 3: the same for a city, 'odlukom gradskog vijeća'.
* čl. 49 st. 1, 3: the 'organi uprave' are the 'općinske službe za upravu'; the 'upravne organizacije' are 'općinski zavodi, općinske
  direkcije i općinske agencije'.
* čl. 34 st. 2: they may be founded 'izuzetno … i u općini i gradu - općinama sa najmanje 50.000 stanovnika, ako za njihovim osnivanjem ima
  stvarne potrebe i ako postoje poslovi koji spadaju u nadležnost upravnih organizacija'; st. 3: 'samo pod uvjetom ako se poslovi … ne mogu
  obavljati u okviru općinskog, odnosno gradskog organa uprave'.
* čl. 1 and 154: it governs administration 'na svim nivoima vlasti u Federaciji', and the cantons must align their regulations with it.

Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 49/06, 51/09; "49/06"):
* čl. 15 st. 1: 'Načelnik/ca u okviru svoje nadležnosti: … - utvrđuje organizaciju službi za upravu i drugih službi jedinice lokalne
  samouprave;'
* čl. 13 st. 2: the council '- obavlja i druge poslove utvrđene zakonom i statutom.'

Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 9/06, 6/20; "ZOTU"):
* čl. 46 st. 4: 'Općinska tijela uprave i općinske upravne organizacije osniva i njihov djelokrug utvrđuje općinski načelnik odlukom …'
  Čl. 45 st. 3: the same for a city, 'gradonačelnik odlukom …'.
* čl. 33 st. 2, 3: real need, suitable tasks, and only if they cannot be done within a body of the administration.

**Services for administration: no conflict.** Within federal law the later 49/06 gives their organisation to the mayor and is also
narrower than 35/05, so it prevails (`services_settled`), and the canton's rule says the same (`services_agree`).

**Administrative organisations: the conflict.** 49/06 čl. 15 speaks of 'službe' only. The 'druge službe' are those of 35/05 čl. 54, which
the mayor founds for expert and technical work; a zavod, a directorate or an agency is not one of them. The council keeps the tasks other
laws give it (49/06 čl. 13 st. 2), so 35/05 čl. 49 st. 4 and 50 st. 3 stand for them. The reading that 'druge službe' includes them is
`organisations_settled_if_services`: on it nothing is left of the conflict.

Modelling choices. Conduct: the organ whose decision founds the body and sets its scope of work; a body is founded by one decision. The
words 'u skladu sa … odgovarajućim zakonom kantona' let the canton add rules on the matter, but the sentence names the council itself, so
no `yields` is set. The population is a field because 35/05 čl. 34 st. 2 allows the founding from 50.000 inhabitants; the witnesses meet
it, so that founding the organisation is lawful under both laws whatever unit the threshold binds (BIH-1452).
-/

namespace BihLaw.Findings.Bih1451

open BihLaw

inductive Unit where
  | city
  | municipality
  deriving Repr, DecidableEq

/-- What is founded. -/
inductive Body where
  /-- 'služba za upravu' -/
  | service
  /-- 'upravna organizacija': zavod, direkcija (ravnateljstvo), agencija -/
  | organisation
  deriving Repr, DecidableEq

inductive Organ where
  | council
  | mayor
  deriving Repr, DecidableEq

/-- A body to be founded in a city or municipality of the canton. -/
structure Founding where
  unit : Unit
  body : Body
  inhabitants : Nat
  /-- 'stvarna potreba' and tasks that belong to an administrative organisation (35/05 čl. 34 st. 2; ZOTU čl. 33 st. 2) -/
  needed : Bool
  /-- the tasks cannot be done within a body of the administration (35/05 čl. 34 st. 3; ZOTU čl. 33 st. 3) -/
  notWithinBody : Bool
  deriving Repr

/-- An administrative organisation both laws allow to be founded; a service has no such conditions. -/
def Allowed (f : Founding) : Prop :=
  f.body = .organisation → 50000 ≤ f.inhabitants ∧ f.needed = true ∧ f.notWithinBody = true

def src3505 (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05", article }

def srcZotu (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 9/06, 6/20", article }

/-- 35/05 čl. 49 st. 4 (quoted above; in force 28. 6. 2005). Conditions: a municipality; a service or an administrative organisation, the
latter where čl. 34 st. 2 and 3 allow it. -/
def councilMunicipal : Norm Founding Organ :=
  { source := src3505 "čl. 49 st. 4"
    enacted := 20050628
    scope := fun f => f.unit = .municipality ∧ Allowed f
    deontic := .duty fun _ o => o = .council }

/-- 35/05 čl. 50 st. 3 (quoted above). Conditions: a city; otherwise as čl. 49 st. 4. -/
def councilCity : Norm Founding Organ :=
  { councilMunicipal with
    source := src3505 "čl. 50 st. 3"
    scope := fun f => f.unit = .city ∧ Allowed f }

/-- ZOTU čl. 46 st. 4 (quoted above; wording of 6/20, in force 19. 3. 2020). Conditions: a municipality; an administrative organisation
only on the conditions of čl. 33 st. 2 and 3, which have no threshold. -/
def mayorMunicipal : Norm Founding Organ :=
  { source := srcZotu "čl. 46 st. 4"
    enacted := 20200319
    scope := fun f => f.unit = .municipality ∧ (f.body = .organisation → f.needed = true ∧ f.notWithinBody = true)
    deontic := .duty fun _ o => o = .mayor }

/-- ZOTU čl. 45 st. 3 (quoted above). Conditions: a city; otherwise as čl. 46 st. 4. -/
def mayorCity : Norm Founding Organ :=
  { mayorMunicipal with
    source := srcZotu "čl. 45 st. 3"
    scope := fun f => f.unit = .city ∧ (f.body = .organisation → f.needed = true ∧ f.notWithinBody = true) }

/-- 49/06 čl. 15 st. 1, seventh indent (quoted above; in force 7. 9. 2006), in municipalities. Condition: a service. -/
def mayorOrganisesServices : Norm Founding Organ :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 49/06, 51/09", article := "čl. 15 st. 1 alineja 7" }
    enacted := 20060907
    scope := fun f => f.unit = .municipality ∧ f.body = .service
    deontic := .duty fun _ o => o = .mayor }

/-- The witness: a municipality of 50.000 inhabitants founds a municipal agency for which there is a real need and whose tasks its
services cannot do. -/
def agency : Founding :=
  { unit := .municipality, body := .organisation, inhabitants := 50000, needed := true, notWithinBody := true }

/-- Both articles govern the founding of the agency: the federal law wants the council's decision, the cantonal law the mayor's. The
laws belong to two legal orders and neither yields to the other. -/
theorem conflict : GenuineConflict councilMunicipal mayorMunicipal := by
  refine ⟨agency, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => ⟨by decide, rfl, rfl⟩⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => ⟨rfl, rfl⟩⟩, ?_⟩,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩
  intro o ⟨h₁, h₂⟩
  have a : o = .council := h₁
  have b : o = .mayor := h₂
  rw [a] at b
  cases b

/-- The same in a city. -/
theorem conflict_city : GenuineConflict councilCity mayorCity := by
  refine ⟨{ agency with unit := .city }, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => ⟨by decide, rfl, rfl⟩⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, fun _ => ⟨rfl, rfl⟩⟩, ?_⟩,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩
  intro o ⟨h₁, h₂⟩
  have a : o = .council := h₁
  have b : o = .mayor := h₂
  rw [a] at b
  cases b

/-- A norm of 49/06 whose scope lies within that of 35/05 čl. 49 st. 4 is settled over it. -/
theorem settled_over_council {n : Norm Founding Organ} (hs : n.source = mayorOrganisesServices.source)
    (he : n.enacted = 20060907) (hsub : ∀ f, n.scope f → councilMunicipal.scope f)
    (hy : ∀ s, ¬ n.yields s) : Settled n councilMunicipal := by
  refine ⟨⟨.posterior, rfl, ?_, ?_, ?_, by decide, ?_⟩, ?_⟩
  · show n.source.jurisdiction = _
    rw [hs]; rfl
  · show n.source.rank = _
    rw [hs]; rfl
  · rw [hs]; decide
  · rw [he]; decide
  · intro β hp
    cases β with
    | specialis => exact hp.2.2.2.elim fun f h => h.2 (hsub f h.1)
    | posterior =>
      have h : n.enacted < 20050628 := hp.2.2.2.2
      omega
    | superior =>
      rcases hp.1 with h | h | h
      · have r : n.source.rank = .law := by rw [hs]; rfl
        have h' : Rank.Above .law n.source.rank := h.2
        rw [r] at h'
        exact Nat.lt_irrefl _ h'
      · cases h.1
      · exact h
    | express =>
      rcases hp with h | h
      · exact hy _ h
      · exact h.1

/-- For the services the federal order itself points to the mayor: 49/06 is later and special. -/
theorem services_settled : Settled mayorOrganisesServices councilMunicipal :=
  settled_over_council rfl rfl
    (fun f h => ⟨h.1, fun ho => by rw [h.2] at ho; cases ho⟩) (fun _ h => h)

/-- And there the canton's rule asks for the same: no collision with 49/06. -/
theorem services_agree (f : Founding) : ¬ Collide mayorOrganisesServices mayorMunicipal f :=
  fun h => h.2.2 .mayor ⟨rfl, rfl⟩

/-- 49/06 does not govern the witness. -/
theorem agency_not_a_service : ¬ mayorOrganisesServices.applies agency := fun h => by cases h.1.2

/-- The reading not taken: 'druge službe' in 49/06 čl. 15 includes administrative organisations. -/
def mayorOrganisesAll : Norm Founding Organ :=
  { mayorOrganisesServices with scope := fun f => f.unit = .municipality ∧ Allowed f }

/-- On that reading the council's power is gone for them too, and the conflict with it. -/
theorem organisations_settled_if_services : Settled mayorOrganisesAll councilMunicipal :=
  settled_over_council rfl rfl (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih1451
