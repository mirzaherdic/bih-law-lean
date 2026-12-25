import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1451, cross-check (MH-1353)

Second formalization, written without reading `BihLaw.Findings.Bih1451` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**The federal rule.** Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine (35/05; in force from
28. 6. 2005) governs the administration 'na svim nivoima vlasti u Federaciji' (čl. 1), cities and municipalities
included (čl. 2 st. 1):

* čl. 49 st. 4: "Općinski organi uprave i općinske upravne organizacije osnivaju se i ukidaju i njihov djelokrug
  utvrđuje odlukom općinskog vijeća o organizaciji i djelokrugu općinskih organa uprave i upravnih organizacija u
  skladu sa ovim Zakonom i odgovarajućim zakonom kantona."
* čl. 50 st. 3: "Gradski organi uprave i gradske upravne organizacije osnivaju se i njihov djelokrug utvrđuje
  odlukom gradskog vijeća …"

**The cantonal rule.** Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj (9/06), as amended by 6/20
(in force from 19. 3. 2020), čl. 45 st. 3: "Gradska tijela uprave i gradske upravne organizacije osniva i njihov
djelokrug utvrđuje gradonačelnik odlukom …"; čl. 46 st. 4: "Općinska tijela uprave i općinske upravne organizacije
osniva i njihov djelokrug utvrđuje općinski načelnik odlukom …".

**Readings.**

* *Services are left out.* The later federal Zakon o principima lokalne samouprave (49/06, in force from 7. 9. 2006)
  čl. 15 st. 1 al. 7 gives the mayor this: "utvrđuje organizaciju službi za upravu i drugih službi jedinice lokalne
  samouprave". The administrative bodies of a municipality or city are its 'službe za upravu' (35/05 čl. 49 st. 1,
  50 st. 1), so for them this is written as an exception to the federal rule. An administrative organisation (zavod,
  direkcija, agencija; čl. 49 st. 3) is not a 'služba': 35/05 names it beside the services, and its 'druge službe'
  are the technical and expert services of čl. 54, which the mayor founds anyway (čl. 54 st. 2 tač. 3). No item of
  49/06 čl. 13 or 15 names administrative organisations, and čl. 13 st. 2 al. 18 leaves the council the
  'druge poslove utvrđene zakonom'. The witnesses are independent organisations, not ones within a service.
* *'u skladu sa … odgovarajućim zakonom kantona'* binds the content of the council's decision to cantonal law as
  well; it does not let the canton name another body. It is not a `yields` clause.
* *When an organisation may be founded* (35/05 čl. 34 st. 2 and 3: need, tasks, 50.000 inhabitants) is a different
  question from *who* founds it, and no condition of čl. 49 st. 4 or 50 st. 3. The conditions are therefore not in the
  scope, but the population is in the situation: `clash_everywhere` gives the collision at every population, and
  `witness` has more than 50.000 inhabitants, so that čl. 34 st. 2 is no obstacle to the founding on any reading.
* Conduct is the body whose decision founds the organisation and sets its scope: one decision, one body. A mayor's
  proposal to the council (49/06 čl. 15 st. 1 al. 4) is a decision of the council.

**Priority.** A federal and a cantonal norm: specialis and posterior do not reach across legal orders, and neither
yields. 35/05 čl. 154 orders the canton to align its rules on administration with this law.
-/

namespace BihLaw.Findings.Bih1451CrossCheck

open BihLaw

/-- The unit of local self-government. -/
inductive Unit where
  | opcina
  | grad
  deriving Repr, DecidableEq

/-- What is founded. -/
inductive Founded where
  /-- 'služba za upravu', the administrative body of a municipality or city -/
  | sluzbaZaUpravu
  /-- 'upravna organizacija' (zavod, direkcija, agencija) that is independent ('samostalna') -/
  | samostalnaUpravnaOrganizacija
  /-- 'upravna organizacija' within a service ('u sastavu službe za upravu') -/
  | upravnaOrganizacijaUSastavu
  deriving Repr, DecidableEq

/-- The founding of a body of local administration, or the setting of its scope ('djelokrug'). -/
structure Situation where
  /-- the municipality or city lies in Županija Zapadnohercegovačka, hence in the Federation -/
  inZapadnohercegovacka : Bool
  /-- municipality or city -/
  jedinica : Unit
  /-- its inhabitants (35/05 čl. 34 st. 2) -/
  inhabitants : Nat
  founded : Founded
  /-- the day of the decision, `YYYYMMDD` -/
  day : Nat
  deriving Repr, DecidableEq

/-- The body whose decision founds the organisation and sets its scope. -/
inductive Body where
  /-- 'općinsko vijeće', 'gradsko vijeće' -/
  | vijece
  /-- 'općinski načelnik', 'gradonačelnik' -/
  | nacelnik
  deriving Repr, DecidableEq

/-- The later federal rule on services: 49/06 čl. 15 st. 1 al. 7, "utvrđuje organizaciju službi za upravu i drugih
službi jedinice lokalne samouprave", from 7. 9. 2006. -/
def services : Exception Situation :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 49/06, 51/09", article := "čl. 15 st. 1 al. 7" },
    holds := fun s => s.founded = .sluzbaZaUpravu ∧ 20060907 ≤ s.day }

/-- 35/05 čl. 49 st. 4 and čl. 50 st. 3. Conditions: a municipality or a city of the Federation; a body of its
administration or an administrative organisation of it; the law in force. Content: 'odlukom općinskog vijeća',
'odlukom gradskog vijeća'. -/
def federal : Norm Situation Body :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 35/05", article := "čl. 49 st. 4; čl. 50 st. 3" },
    enacted := 20050628,
    scope := fun s => s.inZapadnohercegovacka = true ∧ 20050628 ≤ s.day,
    exceptions := [services],
    deontic := .duty fun _ c => c = .vijece }

/-- 9/06 čl. 45 st. 3 and čl. 46 st. 4, as written by 6/20. Conditions: a city or a municipality of the canton; a
body of its administration or an administrative organisation of it; the amendment in force. Content: founded by the
'gradonačelnik', the 'općinski načelnik', by decision. -/
def cantonal : Norm Situation Body :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
        act := "Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj",
        gazette := "Narodne novine Županije Zapadnohercegovačke 9/06, 6/20", article := "čl. 45 st. 3; čl. 46 st. 4" },
    enacted := 20200319,
    scope := fun s => s.inZapadnohercegovacka = true ∧ 20200319 ≤ s.day,
    deontic := .duty fun _ c => c = .nacelnik }

/-- Every founding of an administrative organisation in a municipality or city of the canton since 19. 3. 2020 is a
collision, whatever the population. -/
theorem clash_everywhere (s : Situation) (hz : s.inZapadnohercegovacka = true) (hd : 20200319 ≤ s.day)
    (ho : s.founded ≠ .sluzbaZaUpravu) : Collide federal cantonal s := by
  refine ⟨⟨⟨hz, Nat.le_trans (by decide) hd⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨hz, hd⟩, ?_⟩
  · intro e he
    cases he with
    | head => exact fun h => ho h.1
    | tail _ h => cases h
  · intro c hc
    have h1 : c = Body.vijece := hc.1
    have h2 : c = Body.nacelnik := hc.2
    rw [h1] at h2
    cases h2

/-- Neither norm is settled over the other: two legal orders, no clause by which either gives way. -/
theorem unsettled : ¬ Settled federal cantonal ∧ ¬ Settled cantonal federal :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- An independent zavod of a municipality of the canton with 60.000 inhabitants, founded on 1. 6. 2026. -/
def witness : Situation :=
  { inZapadnohercegovacka := true, jedinica := .opcina, inhabitants := 60000,
    founded := .samostalnaUpravnaOrganizacija, day := 20260601 }

/-- The same zavod in a city. -/
def witnessCity : Situation := { witness with jedinica := .grad }

/-- A municipality of the canton founds an independent zavod on 1. 6. 2026. Federal čl. 49 st. 4 has it founded by a
decision of the municipal council, cantonal čl. 46 st. 4 by a decision of the mayor; one founding decision has one
author. Its 60.000 inhabitants put it above the threshold of federal čl. 34 st. 2; the collision does not depend on
them (`clash_everywhere`). -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨witness, clash_everywhere _ rfl (by decide) (by decide), unsettled⟩

/-- The same for a city: federal čl. 50 st. 3 against cantonal čl. 45 st. 3. -/
theorem conflict_city : GenuineConflictAt federal cantonal witnessCity :=
  ⟨clash_everywhere _ rfl (by decide) (by decide), unsettled⟩

/-- Control: for a 'služba za upravu' the later federal law takes the case out of čl. 49 st. 4 and 50 st. 3, and
nothing collides. -/
theorem no_conflict_for_services (s : Situation) (h : s.founded = .sluzbaZaUpravu) (hd : 20060907 ≤ s.day) :
    ¬ GenuineConflictAt federal cantonal s :=
  not_genuine_of_defeated (Or.inl ⟨services, List.Mem.head _, h, hd⟩)

end BihLaw.Findings.Bih1451CrossCheck
