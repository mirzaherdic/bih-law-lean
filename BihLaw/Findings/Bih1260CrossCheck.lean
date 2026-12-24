import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1260, cross-check (MH-1264)

Second formalization, written without reading `BihLaw.Findings.Bih1260` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1264 and the texts in
`corpus/canton-zapadnohercegovacki/zakon-o-unutarnjim-poslovima/` and
`corpus/state/zakon-o-osnovama-sigurnosti-saobracaja-na-putevima-u-bosni-i-hercegovini/`.

**The texts.**

* ŽZH Zakon o unutarnjim poslovima (ZUP) čl. 2: "Unutarnji poslovi prema ovom Zakonu su poslovi koji se odnose na: …
  - obavljanje poslova koji se odnose na osobne iskaznice, osobno ime, registraciju vozila, polaganje vozačkih
  ispita, izdavanje vozačkih dozvola i drugih poslova koji se odnose na rješavanje u upravnim stvarima koji su ovim
  Zakonom i drugim propisima stavljeni u ovlasti Ministarstva." Čl. 3 st. 1: "Unutarnje poslove iz članka 2. ovog
  Zakona obavlja Ministarstvo." St. 2: "Ministarstvo obavlja poslove iz svoje ovlasti samostalno, na temelju Ustava i
  zakona Županije, Federacije, BiH, odnosno zajednički s drugim ovlaštenim tijelima na način i opseg utvrđen
  zakonom." Čl. 10: the Ministry "obavlja poslove koji se odnose na … polaganje vozačkih ispita, …".
* State Zakon o osnovama sigurnosti saobraćaja (ZOSS) čl. 179 st. 1: "Za poslove provođenja i organiziranja polaganja
  vozačkog ispita odgovorni su organi entiteta, kantona i Brčko Distrikta Bosne i Hercegovine, nadležni za
  obrazovanje." St. 2: "Polaganje vozačkog ispita vrši se pred komisijom koju imenuju organi iz stava (1) ovog
  člana, …". It binds the cantons: čl. 2 st. 1 (cantonal bodies "osigurat će provođenje ovog Zakona"), čl. 255 st. 1
  ("Nadležni organi uskladit će zakone iz svoje nadležnosti s ovim Zakonom u roku od šest mjeseci").

**Readings.**

* 'poslovi koji se odnose na polaganje vozačkih ispita' is read as including the holding of the exam: carrying out and
  organising it is the first of the tasks that relate to taking it, and neither article excepts it.
* The words 'koji su ovim Zakonom i drugim propisima stavljeni u ovlasti Ministarstva' are read with 'drugih poslova'
  only. Read with the whole list, or with the tasks limited to those the state law leaves over (records, the
  licence), nothing collides: `compatible_on_narrow_reading`. This is the point on which the finding rests.
* The Ministry performs its tasks 'samostalno' (čl. 3 st. 2), jointly only as a law provides; čl. 179 provides for no
  joint holding of the exam. So one body carries out and organises an exam.
* Čl. 3 st. 2 ('na temelju … zakona … BiH') names the legal basis of the Ministry's work. It is not a clause by which
  čl. 2 or čl. 10 gives way to another law, so `yields` is left at its default.

**Priority.** A cantonal law against a state law: two legal orders, no clause between them (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1260CrossCheck

open BihLaw

/-- Bodies that may hold a driving exam in the canton. -/
inductive Body where
  /-- the ŽZH Ministry of Internal Affairs (ZUP čl. 1) -/
  | internalAffairs
  /-- the canton's authority for education (ZOSS čl. 179 st. 1) -/
  | education
  | other
  deriving DecidableEq, Repr

/-- Whose authorities ZOSS čl. 179 st. 1 names. -/
inductive Territory where
  | zapadnohercegovacka | otherCanton | rs | brcko
  deriving DecidableEq, Repr

/-- An administrative task that arises. -/
structure Situation where
  /-- where the task arises -/
  territory : Territory
  /-- the task is the holding of a driving exam ('polaganje vozačkih ispita', 'vozački ispit') -/
  drivingExam : Bool

/-- Who does what for the exam. -/
structure Conduct where
  /-- the body that carries out and organises the exam ('provođenje i organiziranje') -/
  holdsExam : Body
  /-- the body that appoints the examination commission -/
  appointsCommission : Body
  /-- the body that does the remaining work connected with exams, such as records -/
  keepsRecords : Body

def zup : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o unutarnjim poslovima"
    gazette := "Narodne novine Županije Zapadnohercegovačke 12/03, 1/04 (ispravka), 16/08, 14/16, 15/21"
    article := "čl. 2; čl. 3 st. 1; čl. 10" }

def zoss : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26"
    article := "čl. 179 st. 1; čl. 179 st. 2" }

/-- ZUP čl. 2, čl. 3 st. 1, čl. 10: "Unutarnje poslove iz članka 2. ovog Zakona obavlja Ministarstvo", among them
"poslov[i] koji se odnose na … polaganje vozačkih ispita". Conditions: a driving exam, in the canton (čl. 1:
"unutarnji poslovi iz nadležnosti Županije Zapadnohercegovačke"). Met when the Ministry does all work on the exam. No
exception is written. -/
def ministry : Norm Situation Conduct :=
  { source := zup
    scope := fun s => s.territory = .zapadnohercegovacka ∧ s.drivingExam = true
    deontic := .duty fun _ c => c.holdsExam = .internalAffairs ∧ c.keepsRecords = .internalAffairs }

/-- ZOSS čl. 179 st. 1–2: the authorities 'nadležni za obrazovanje' of the entities, the cantons and Brčko are
responsible for "poslove provođenja i organiziranja polaganja vozačkog ispita" and appoint the commission. Condition: a
driving exam, anywhere in BiH. In the canton the authority is the canton's own. No exception is written. -/
def educationAuthority : Norm Situation Conduct :=
  { source := zoss
    scope := fun s => s.drivingExam = true
    deontic := .duty fun _ c => c.holdsExam = .education ∧ c.appointsCommission = .education }

/-- A driving exam in Zapadnohercegovački kanton. -/
def witness : Situation := { territory := .zapadnohercegovacka, drivingExam := true }

/-- A candidate takes the driving exam in Zapadnohercegovački kanton. It is an internal affair the Ministry of Internal
Affairs carries out (ZUP čl. 2, 3, 10) and a driving exam the canton's authority for education carries out and
organises (ZOSS čl. 179). One body holds the exam, so no conduct honours both; the laws belong to two legal orders and
neither yields. -/
theorem conflict : GenuineConflict ministry educationAuthority := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, by intro x hx; cases hx⟩, ⟨rfl, by intro x hx; cases hx⟩, ?_⟩, ?_⟩
  · intro c ⟨h1, h2⟩
    have h := h1.1.symm.trans h2.1
    cases h
  · exact unsettled_of_order_ne (by simp [ministry, educationAuthority, zup, zoss]) (fun h => h) (fun h => h)

/-- The cantonal articles read narrowly: only the work connected with exams that čl. 179 does not give to another
body. -/
def ministryNarrow : Norm Situation Conduct :=
  { ministry with deontic := .duty fun _ c => c.keepsRecords = .internalAffairs }

/-- Control: on the narrow reading one conduct honours both everywhere, so there is no conflict. -/
theorem compatible_on_narrow_reading : ¬ GenuineConflict ministryNarrow educationAuthority := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨.education, .education, .internalAffairs⟩ ⟨rfl, rfl, rfl⟩

end BihLaw.Findings.Bih1260CrossCheck
