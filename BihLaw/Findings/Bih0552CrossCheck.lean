import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0552, cross-check (MH-606)

Second formalization, written without reading `BihLaw.Findings.Bih0552` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH
18/03):

* čl. 16 st. 2: "Obavezno obrazovanje počinje u kalendarskoj godini u kojoj dijete do 1. aprila navršava
  šest godina života …": the start year is fixed by law.
* čl. 16 st. 4: "Nadležne obrazovne vlasti, na inicijativu ili uz saglasnost roditelja i uz konsultacije s
  drugim stručnim i nadležnim institucijama, mogu dozvoliti jednu godinu ranijeg ili odgođenog početka
  obaveznog obrazovanja, ukoliko je to u najboljem interesu djeteta." The only departure from st. 2 the act
  allows; without the parents' initiative or consent a deferral is not allowed, so st. 2 holds: the start is
  not deferred. Read as a duty (st. 2) with st. 4 as its exception.
* čl. 1 st. 16: the competent education authorities of the cantons ("nadležne obrazovne vlasti") and the
  schools "obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom". The municipal/city
  body "nadležno za poslove školstva" that decides on enrolment under the cantonal law acts within the
  canton's education system and is read as bound alike.

**Cantonal law.** Zakon o osnovnom školstvu (Narodne novine Županije Posavske 12/19 – prečišćeni tekst,
18/21, 11/22, 14/22, 7/23, 7/24):

* čl. 40 st. 2: "Prije upisa u prvi razred osnovne škole obvezno je utvrđivanje psihofizičkog stanja
  djeteta. Psihofizičko stanje djeteta utvrđuje se komisijski. Komisiju čine liječnik, psiholog-pedagog i
  učitelj."
* čl. 40 st. 3: "Ukoliko je dijete školski obveznik, a njegovo postojeće psiho-fizičko stanje mu ne jamči
  neometano praćenje programa u prvom razredu, komisija iz stavka 2. ovog članka može predložiti odlaganje
  upisa za godinu dana, ukoliko je to u najboljem interesu djeteta."
* čl. 40 st. 4: "Rješenje o odlaganju upisa za godinu dana donosi Općinsko/Gradsko tijelo uprave nadležno
  za poslove školstva."
* Neither paragraph asks for the parents' initiative or consent. Read together: on the commission's
  proposal the municipal body may defer enrolment by a year (a permission).

**Witness cohort.** A child six by 1 April (so the state law starts it this year) is also a "školski
obveznik" of the cantonal law (six before the first grade starts, čl. 40 st. 1, čl. 38 st. 1), so a
deferral is a deferral under both laws.

**Open words.** "ukoliko je to u najboljem interesu djeteta" in čl. 40 st. 3 is a condition of the
permission only the commission (and the deciding body) can determine: an `OpenTerm`, taken as a
hypothesis by `conflict`. The same words in the state exception, and its consultations, are left out of
that exception: that makes the exception hold more often and so can only weaken the conflict; the
witness falls outside it anyway (no parental initiative or consent). Whether the child's psychophysical
state "ne jamči neometano praćenje programa" is the commission's finding of fact, recorded in its
proposal; it is the field `notReady`.
-/

namespace BihLaw.Findings.Bih0552CrossCheck

open BihLaw

/-- A child about to begin primary education. -/
structure Situation where
  /-- the child's education is organised by competent education authorities and schools in BiH (čl. 1 st. 16) -/
  inBiH : Bool
  /-- a child of Županija Posavska (ŽP čl. 1 st. 1) -/
  posavina : Bool
  /-- the child turns six on or before 1 April of the current year (Okvirni zakon čl. 16 st. 2) -/
  sixByApril : Bool
  /-- the child will be six before the first grade starts: a "školski obveznik" (ŽP čl. 40 st. 1, st. 3) -/
  schoolObligated : Bool
  /-- the commission found that its psychophysical state does not guarantee it can follow the first-grade
  programme unhindered (ŽP čl. 40 st. 3) -/
  notReady : Bool
  /-- the commission (doctor, psychologist-pedagogue, teacher, st. 2) proposed deferring enrolment (st. 3) -/
  commissionProposed : Bool
  /-- the parents took the initiative for, or consented to, the deferral (Okvirni zakon čl. 16 st. 4) -/
  parentsInitiativeOrConsent : Bool
  deriving Repr, DecidableEq

/-- What the competent body does about the child's start: defer it by a year or not. -/
structure Conduct where
  deferred : Bool
  deriving Repr, DecidableEq

def ozoso (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 18/03", article }

def zos (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24",
    article }

/-- ŽP čl. 40 st. 3: "ukoliko je to u najboljem interesu djeteta". -/
def bestInterest : OpenTerm Situation :=
  { term := "ukoliko je to u najboljem interesu djeteta",
    source := zos "čl. 40 st. 3",
    decidedBy := "the enrolment commission (proposal) and the Općinsko/Gradsko tijelo uprave nadležno za poslove školstva (rješenje, čl. 40 st. 4)",
    why := "the law gives no criteria for the child's best interest" }

/-- Okvirni zakon čl. 16 st. 4: a deferral the competent authorities allow on the parents' initiative or
with their consent. -/
def parentalDeferral : Exception Situation :=
  { source := ozoso "čl. 16 st. 4", holds := fun s => s.parentsInitiativeOrConsent = true }

/-- Okvirni zakon čl. 16 st. 2 (read with st. 4): compulsory education "počinje u kalendarskoj godini u
kojoj dijete do 1. aprila navršava šest godina života"; the start is not deferred. Conditions: a child in
BiH six by 1 April. Exception: st. 4, a deferral on the parents' initiative or with their consent. -/
def noDeferralWithoutParents : Norm Situation Conduct :=
  { source := ozoso "čl. 16 st. 2",
    enacted := 20030701,
    scope := fun s => s.inBiH = true ∧ s.sixByApril = true,
    exceptions := [parentalDeferral],
    deontic := .duty fun _ c => c.deferred = false }

/-- ŽP čl. 40 st. 3, 4: where the child is a "školski obveznik" and its psychophysical state "mu ne jamči
neometano praćenje programa u prvom razredu", the commission "može predložiti odlaganje upisa za godinu
dana, ukoliko je to u najboljem interesu djeteta", and the municipal body "donosi rješenje o odlaganju".
Conditions: a child of Županija Posavska, school-obligated, not ready, the commission's proposal, the best
interest (open). Allows: deferral. -/
def cantonDeferral : Norm Situation Conduct :=
  { source := zos "čl. 40 st. 3",
    scope := fun s => s.posavina = true ∧ s.schoolObligated = true ∧ s.notReady = true ∧
      s.commissionProposed = true ∧ bestInterest.Holds s,
    deontic := .permission fun _ c => c.deferred = true }

/-- The witness: a child of Odžak who turns six on 10 March 2027; the commission finds it not ready for the
first grade and proposes a deferral in its best interest; the parents neither asked for nor agree to one. -/
def witness : Situation :=
  { inBiH := true, posavina := true, sixByApril := true, schoolObligated := true, notReady := true,
    commissionProposed := true, parentsInitiativeOrConsent := false }

theorem state_applies : noDeferralWithoutParents.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [noDeferralWithoutParents, List.mem_singleton] at he
  subst he
  simp [parentalDeferral, witness]

theorem canton_applies (h : bestInterest.Holds witness) : cantonDeferral.applies witness :=
  ⟨⟨rfl, rfl, rfl, rfl, h⟩, by intro e he; cases he⟩

/-- The cantonal body may defer; the Okvirni zakon forbids a deferral without the parents. -/
theorem clash : Deontic.Clash cantonDeferral.deontic noDeferralWithoutParents.deontic witness :=
  ⟨⟨true⟩, rfl, by decide⟩

/-- A child of Županija Posavska six by 1 April 2027, whom the enrolment commission finds not ready and
proposes to defer in its best interest (if the commission so determines), while the parents neither ask
for nor agree to a deferral: the cantonal law lets the municipal body defer its enrolment by a year; the
Okvirni zakon starts its education in 2027 and allows a deferral only on the parents' initiative or with
their consent. Different legal orders, neither yielding: genuine. -/
theorem conflict (h : bestInterest.Holds witness) :
    GenuineConflict cantonDeferral noDeferralWithoutParents :=
  ⟨witness, ⟨canton_applies h, state_applies, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0552CrossCheck
