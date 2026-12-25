import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1889, cross-check (MH-1715)

Second formalization, written without reading `BihLaw.Findings.Bih1889` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**The federal rule.** Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine (35/05) governs the
administration 'na svim nivoima vlasti u Federaciji' (čl. 1). For the cantons:

* čl. 47 st. 2: "Kantonalne upravne organizacije su: kantonalni zavodi, kantonalne direkcije i kantonalne agencije."
* čl. 47 st. 3: they may be independent or within a cantonal ministry.
* čl. 46: a cantonal law founds them "u skladu sa ovim Zakonom i kantonalnim zakonom"; čl. 31 st. 1: the bodies and
  organisations founded are those "predviđeni ovim Zakonom".

**The cantonal rule.** Zakon o organizovanju i djelokrugu kantonalnih ministarstava i drugih tijela kantonalne uprave
Srednjobosanskog kantona (15/12, 11/19) čl. 18 st. 1: "Samostalne kantonalne upravne organizacije su: a) Kantonalni
arhiv; b) Kantonalni zavod za urbanizam, …". Čl. 19 gives the archive "određene stručne i druge poslove koji pretežno
zahtijevaju primjenu stručnih i naučnih metoda rada te s njima povezane upravne poslove" in archival matters.

**The reading that decides.** Is čl. 47 st. 2 a closed list of the *names* (forms) an organisation may bear, or only of
*kinds*, told apart by their tasks?

* *Names* (`federal`, the reading of the claim). Čl. 40 st. 1 has the same list for the Federation, and st. 2 adds that
  a federal law may found "federalne upravne organizacije drugog naziva …, ako je to adekvatnije materiji". So the act
  itself treats the list as one of names, and needs a clause to leave it. For the cantons čl. 47 has no such clause, and
  čl. 48 st. 1, which lists what applies to them too, names čl. 38, 39, 41 and 42, not čl. 40.
* *Kinds* (`federalByTasks`, a control). Čl. 41, which čl. 48 st. 1 tač. 2 applies to the cantons, founds a zavod for
  "određenih stručnih i drugih poslova koji pretežno zahtijevaju primjenu stručnih i naučnih metoda rada", the words of
  the cantonal čl. 19. If the tasks make a zavod, the archive is one whatever it is called, and nothing collides
  (`no_conflict_by_tasks`). This leaves čl. 40 st. 2 without a function.

**Priority.** A federal and a cantonal norm: specialis and posterior do not reach across legal orders, and neither
yields. Čl. 154 of 35/05 orders the cantons to align their rules on administration with it.

**Dates.** 35/05 is in force from 28. 6. 2005. The Assembly's act 15/12 is of 2. 11. 2012 and in force on the eighth
day after a publication whose day the corpus does not have; the lower bound used here is 10. 11. 2012.
-/

namespace BihLaw.Findings.Bih1889CrossCheck

open BihLaw

/-- The level whose law founds the organisation. -/
inductive Level where
  | federacija
  | srednjobosanskiKanton
  deriving Repr, DecidableEq

/-- What the organisation is founded for: cantonal čl. 19 and čl. 20. -/
inductive Field where
  /-- the archival matters of čl. 19 -/
  | arhivskaDjelatnost
  /-- planning and protection of heritage, čl. 20 -/
  | prostornoPlaniranje
  /-- any other field -/
  | drugo
  deriving Repr, DecidableEq

/-- An administrative organisation ('upravna organizacija') is founded or kept by law. -/
structure Situation where
  level : Level
  /-- 'samostalna', not within a ministry -/
  samostalna : Bool
  field : Field
  /-- the day, `YYYYMMDD` -/
  day : Nat
  deriving Repr, DecidableEq

/-- The name (form) the organisation bears. -/
inductive Naziv where
  | zavod
  | direkcija
  | agencija
  | arhiv
  deriving Repr, DecidableEq

/-- The nature of its tasks, by which čl. 41 and čl. 42 tell the kinds apart. -/
inductive Poslovi where
  /-- čl. 41 (zavod): tasks mainly needing expert and scientific methods -/
  | strucniINaucni
  /-- čl. 42 (direkcija, agencija): expert tasks mainly of an economic character -/
  | privredni
  /-- neither -/
  | drugi
  deriving Repr, DecidableEq

/-- How the canton sets the organisation up. -/
structure Setup where
  naziv : Naziv
  poslovi : Poslovi
  deriving Repr, DecidableEq

def federalSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05", article := "čl. 47 st. 2" }

/-- 35/05 čl. 47 st. 2: "Kantonalne upravne organizacije su: kantonalni zavodi, kantonalne direkcije i kantonalne
agencije." Conditions: a cantonal administrative organisation, independent or within a ministry (st. 3); the law in
force. Content: one of the three names. -/
def federal : Norm Situation Setup :=
  { source := federalSource,
    enacted := 20050628,
    scope := fun s => s.level = .srednjobosanskiKanton ∧ 20050628 ≤ s.day,
    deontic := .duty fun _ c => c.naziv = .zavod ∨ c.naziv = .direkcija ∨ c.naziv = .agencija }

/-- The same provision read as a list of kinds, told apart by the tasks of čl. 41 and čl. 42 (applied to the cantons by
čl. 48 st. 1 tač. 2), the name being free. -/
def federalByTasks : Norm Situation Setup :=
  { federal with
    deontic := .duty fun _ c => c.poslovi = .strucniINaucni ∨ c.poslovi = .privredni }

/-- 15/12 čl. 18 st. 1 tač. a, with čl. 19. Conditions: an independent administrative organisation of the canton, for
archival matters; the law in force. Content: it is the 'Kantonalni arhiv', with tasks "koji pretežno zahtijevaju
primjenu stručnih i naučnih metoda rada". -/
def cantonal : Norm Situation Setup :=
  { source :=
      { jurisdiction := .canton "Srednjobosanski", rank := .law,
        act := "Zakon o organizovanju i djelokrugu kantonalnih ministarstava i drugih tijela kantonalne uprave Srednjobosanskog kantona",
        gazette := "Službene novine Srednjobosanskog kantona 15/12, 11/19", article := "čl. 18 st. 1 tač. a" },
    enacted := 20121110,
    scope := fun s => s.level = .srednjobosanskiKanton ∧ s.samostalna = true ∧ s.field = .arhivskaDjelatnost ∧
      20121110 ≤ s.day,
    deontic := .duty fun _ c => c.naziv = .arhiv ∧ c.poslovi = .strucniINaucni }

/-- Neither norm is settled over the other: two legal orders, no clause by which either gives way. -/
theorem unsettled : ¬ Settled cantonal federal ∧ ¬ Settled federal cantonal :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The independent organisation for archival matters of Srednjobosanski kanton, on 1. 6. 2026. -/
def witness : Situation :=
  { level := .srednjobosanskiKanton, samostalna := true, field := .arhivskaDjelatnost, day := 20260601 }

/-- On 1. 6. 2026 Srednjobosanski kanton has an independent administrative organisation for archival matters. By čl. 18
st. 1 a of its law that organisation is the 'Kantonalni arhiv'; by federal čl. 47 st. 2 a cantonal administrative
organisation is a zavod, a direkcija or an agencija. It is one organisation with one name, so no set-up honours both. -/
theorem conflict : GenuineConflict cantonal federal := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, ?_⟩, unsettled⟩
  intro c hc
  have h1 : c.naziv = .arhiv := hc.1.1
  have h2 : c.naziv = .zavod ∨ c.naziv = .direkcija ∨ c.naziv = .agencija := hc.2
  rw [h1] at h2
  rcases h2 with h | h | h <;> cases h

/-- Control: if čl. 47 st. 2 lists kinds told apart by their tasks, the archive is a zavod by čl. 41 and nothing
collides. The finding therefore rests on the reading by names. -/
theorem no_conflict_by_tasks : ¬ GenuineConflict cantonal federalByTasks := by
  intro ⟨_, hc, _⟩
  exact hc.2.2 ⟨.arhiv, .strucniINaucni⟩ ⟨⟨rfl, rfl⟩, Or.inl rfl⟩

end BihLaw.Findings.Bih1889CrossCheck
