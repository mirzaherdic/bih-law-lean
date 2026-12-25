import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1889: 'Kantonalni arhiv' as an independent administrative organisation of Srednjobosanski kanton (Zakon o organizovanju i djelokrugu kantonalnih ministarstava čl. 18 st. 1 a) vs cantonal administrative organisations are institutes, directorates and agencies (FBiH Zakon o organizaciji organa uprave čl. 47 st. 2)

Proved here (MH-1387), kind `duty_conflict`.

FBiH Zakon o organizaciji organa uprave (ZOOU; 35/05):
* čl. 46: cantonal administrative organisations 'osnivaju se … kantonalnim zakonom o organizaciji i djelokrugu … u skladu sa ovim Zakonom i kantonalnim zakonom'.
* čl. 47 st. 2: 'Kantonalne upravne organizacije su: kantonalni zavodi, kantonalne direkcije i kantonalne agencije.'
* čl. 40, for the Federation: st. 1 the same list; st. 2 'Federalnim zakonom … mogu se osnivati federalne upravne organizacije drugog naziva …, ako je to
  adekvatnije materiji'.
* čl. 48: st. 1 tač. 2 applies čl. 41 and 42 to cantonal organisations, st. 2 čl. 43 and 44; čl. 40 st. 2 is applied by neither.

SBK Zakon o organizovanju … (ZOD; 15/12 with 11/19 applied in this project; the correction 17/12 is missing) čl. 18 st. 1: 'Samostalne kantonalne upravne
organizacije su: a) Kantonalni arhiv; b) Kantonalni zavod za urbanizam …'.

Doubts of the candidate, and how they are decided here.
* Does the list fix the designation, or only kinds of work? The designation. čl. 40 st. 2 permits, for the Federation, organisations 'drugog naziva' beside the
  same list: if the list left the name free, that permission would say nothing. čl. 48 then names what the cantons share with the Federation and leaves it out.
  On the other reading (the archive does the work čl. 41 gives an institute, as ZOD čl. 19 describes it in the words of čl. 41) nothing collides: `compatible_if_kind_of_work`.
* ZOD itself puts the archive beside a 'Kantonalni zavod', so it does not call it one.
* A federal law on archives might provide for cantonal archives; none is in the corpus and none was read.

Modelling choices. Situation: one administrative organisation to be founded by a canton's law. Conduct: the designation under which it is founded.
-/

namespace BihLaw.Findings.Bih1889

open BihLaw

/-- The designation under which an administrative organisation is founded. -/
inductive Designation where
  | zavod
  | direkcija
  | agencija
  | arhiv
  deriving DecidableEq, Repr

/-- One administrative organisation founded by a law. -/
structure Organisation where
  /-- It is founded by a canton (ZOOU čl. 46, 47), not by the Federation (čl. 36, 40) or a municipality (čl. 49). -/
  cantonal : Bool
  /-- The canton is Srednjobosanski kanton. -/
  srednjobosanski : Bool
  /-- It is the independent organisation for archival material (ZOD čl. 18 st. 1 a, čl. 19). -/
  archival : Bool
  deriving DecidableEq, Repr

/-- ZOD čl. 18 st. 1 a (quoted above).

Conditions encoded: the canton's own independent organisation for archival material. Compliant: it is founded as 'Kantonalni arhiv'. -/
def archive : Norm Organisation Designation :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o organizovanju i djelokrugu kantonalnih ministarstava i drugih tijela kantonalne uprave Srednjobosanskog kantona",
        gazette := "Službene novine Srednjobosanskog kantona 15/12, 11/19",
        article := "čl. 18 st. 1 tač. a" }
    scope := fun o => o.cantonal = true ∧ o.srednjobosanski = true ∧ o.archival = true
    deontic := .duty fun _ d => d = .arhiv }

/-- ZOOU čl. 47 st. 2 with čl. 46 (quoted above).

Conditions encoded: any cantonal administrative organisation, independent or within a ministry (čl. 47 st. 3). Compliant: it is an institute, a directorate or an agency. -/
def closedList : Norm Organisation Designation :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 35/05",
        article := "čl. 47 st. 2" }
    scope := fun o => o.cantonal = true
    deontic := .duty fun _ d => d = .zavod ∨ d = .direkcija ∨ d = .agencija }

/-- Witness: the canton's archive. The cantonal law founds it as 'Kantonalni arhiv'; the federal list, which governs every cantonal administrative
organisation, has no such designation. No designation honours both. Two legal orders and no clause giving way: nothing settles it. -/
theorem conflict : GenuineConflict archive closedList :=
  ⟨⟨true, true, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ⟨h, h'⟩ => by subst h; rcases h' with h' | h' | h' <;> cases h'⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- čl. 47 st. 2 read as a list of kinds of work: the archive is an institute by its work (ZOD čl. 19, ZOOU čl. 41), under any name. -/
def kindOfWork : Norm Organisation Designation :=
  { closedList with
    deontic := .duty fun o d => o.archival = true ∨ d = .zavod ∨ d = .direkcija ∨ d = .agencija }

/-- On that reading, not followed here, nothing collides. -/
theorem compatible_if_kind_of_work (o : Organisation) : ¬ Collide archive kindOfWork o :=
  fun ⟨h, _, hc⟩ => hc .arhiv ⟨rfl, Or.inl h.1.2.2⟩

end BihLaw.Findings.Bih1889
