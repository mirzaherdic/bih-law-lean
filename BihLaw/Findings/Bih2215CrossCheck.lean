import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2215, cross-check (MH-1946)

Second formalization, written without reading `BihLaw.Findings.Bih2215` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1946 and the texts in
`corpus/canton-10/zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-hercegbosanskoj-zupaniji/`
(1/14, 5/16, 1/22, 10/22) and `corpus/fbih/krivicni-zakon-federacije-bosne-i-hercegovine/` ("KZ", as amended to 58/25).

**The texts.**

* Čl. 35 st. 1 tač. h (civil servants) and čl. 89 st. 1 tač. h (employees, 'namještenici'), the same words: "u državnu
  službu ne mogu biti primljene osobe protiv kojih se vodi kazneni postupak ili koje su osuđene za kaznena djela za
  koje je propisana kazna od najmanje dvije godine zatvora prema domaćem ili međunarodnom pravu za kaznena djela protiv
  života i tijela, čovječnosti, morala, javnog ili privatnog vlasništva, javne uprave i javnog interesa ili zbog
  pronevjere u javnom sektoru, osim ako je nastupila rehabilitacija prema posebnom zakonu."
* KZ čl. 14 st. 1: the general part applies "prema učiniteljima svih krivičnih djela propisanih zakonima u Federaciji".
* KZ čl. 117 st. 2: "Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana
  kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne."; st. 1 and čl. 118 st. 2 tač. a and b:
  a consequence is, among others, a ban on performing duties in bodies of authority or on acquiring an occupation.
* KZ čl. 125 st. 1 tač. b: a suspended sentence is erased one year after the probation period has ended; st. 7: the
  offender then counts as not convicted.

**The norms.** The conduct is how the body treats the applicant because of the conviction.

* *Duty* (canton): not to admit an applicant convicted of a listed offence for which at least two years of prison are laid
  down. The article looks at the penalty laid down for the offence, not at the one imposed, so a suspended sentence
  counts: its bearer is 'osuđen' (KZ čl. 62 st. 1 'ako osuđeni … ne učini novo krivično djelo'). 'Osim ako je nastupila
  rehabilitacija' is an exception; no special law on it is known, and the KZ's erasure is read as one.
* *Duty* (KZ čl. 117 st. 2): no bar may follow from a conviction to a suspended sentence (or a fine, a court warning, a
  release from punishment). Whoever decides on admission may not exclude the applicant because of it.

**'Propisana kazna od najmanje dvije godine'** may mean a range that reaches two years or one that starts at two. The witness
meets both: arson with damage over 100.000 KM, KZ čl. 301 st. 2 (chapter XXV, against property), carries "kaznom zatvora od
dvije do dvanaest godina". A suspended sentence is possible for it: up to two years may be suspended (čl. 62 st. 3), and
the penalty may be mitigated to six months (čl. 51 st. 1 tač. c), so čl. 62 st. 4 does not stand in the way.

**Reading the bar as a legal consequence.** The cantonal law does not call it so. A bar on entering a public service
because of a conviction is what čl. 117 st. 1 and čl. 118 st. 2 describe. The conflict rests on this reading: čl. 121 st. 1, which
would catch another kind of bar, speaks only of prison sentences.

**Priority.** A cantonal law and a law of the Federation, without a clause by which either gives way: not settled.
-/

namespace BihLaw.Findings.Bih2215CrossCheck

open BihLaw

inductive Post where
  /-- državni službenik (čl. 35) -/
  | civilServant
  /-- namještenik (čl. 89) -/
  | employee
  deriving DecidableEq, Repr

inductive Sanction where
  | prison
  | suspendedSentence
  | fine
  | courtWarning
  | releasedFromPunishment
  deriving DecidableEq, Repr

/-- An application for a post in the canton's civil service by a person with one conviction. -/
structure Situation where
  post : Post
  applicant : Bool
  convicted : Bool
  /-- the offence is one of the laws in the Federation (KZ čl. 14 st. 1) -/
  offenceOfFederationLaws : Bool
  /-- against life and body, humanity, morals, public or private property, public administration and public interest,
  or embezzlement in the public sector -/
  listedOffence : Bool
  /-- the lowest and the highest prison sentence laid down for the offence, in months -/
  prescribedMinMonths : Nat
  prescribedMaxMonths : Nat
  sanction : Sanction
  /-- rehabilitation has taken place (KZ čl. 125: the conviction is erased) -/
  rehabilitated : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | refusedForConviction
  | notRefusedForConviction
  deriving DecidableEq, Repr

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji"
    gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22"
    article }

def kzSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- Čl. 35 and 89 st. 1 tač. h: who is convicted of a listed offence with at least two years of prison laid down is not admitted,
on the narrower reading (the range starts at two years), unless rehabilitated. Both posts have the same rule. -/
def refuse : Norm Situation Conduct :=
  { source := cantonSrc "čl. 35 st. 1 tač. h; čl. 89 st. 1 tač. h"
    scope := fun s => s.applicant = true ∧ s.convicted = true ∧ s.listedOffence = true ∧
      24 ≤ s.prescribedMinMonths
    exceptions := [{ source := cantonSrc "čl. 35 st. 1 tač. h; čl. 89 st. 1 tač. h"
                     holds := fun s => s.rehabilitated = true }]
    deontic := .duty fun _ c => c = .refusedForConviction }

/-- The same on the wider reading: the range reaches two years. -/
def refuseWide : Norm Situation Conduct :=
  { refuse with
    scope := fun s => s.applicant = true ∧ s.convicted = true ∧ s.listedOffence = true ∧
      24 ≤ s.prescribedMaxMonths }

/-- KZ čl. 117 st. 2: after a fine, a court warning, a suspended sentence or a release from punishment no legal consequence can
arise, so nobody may be refused because of the conviction. -/
def noConsequence : Norm Situation Conduct :=
  { source := kzSrc "čl. 117 st. 2"
    scope := fun s => s.convicted = true ∧ s.offenceOfFederationLaws = true ∧ s.sanction ≠ .prison
    deontic := .duty fun _ c => c = .notRefusedForConviction }

/-- An applicant for the given post with a suspended sentence, its probation still running, for arson
with damage over 100.000 KM (KZ čl. 301 st. 2, two to twelve years). -/
def witness (p : Post) : Situation :=
  { post := p
    applicant := true
    convicted := true
    offenceOfFederationLaws := true
    listedOffence := true
    prescribedMinMonths := 24
    prescribedMaxMonths := 144
    sanction := .suspendedSentence
    rehabilitated := false }

theorem unsettled : ¬ Settled refuse noConsequence ∧ ¬ Settled noConsequence refuse :=
  unsettled_of_order_ne (by simp [refuse, noConsequence, kzSrc, cantonSrc])
    (by simp [refuse]) (by simp [noConsequence])

/-- For either post the collision is genuine. -/
theorem conflict_for (p : Post) : GenuineConflictAt refuse noConsequence (witness p) :=
  ⟨⟨by simp [Norm.applies, refuse, witness], by simp [Norm.applies, noConsequence, witness],
    by rintro c ⟨h, h'⟩; cases h; cases h'⟩, unsettled⟩

/-- **The conflict.** The cantonal law refuses the applicant because of the conviction until rehabilitation; under the KZ no bar
can follow from a suspended sentence. -/
theorem conflict : GenuineConflict refuse noConsequence :=
  ⟨witness .civilServant, conflict_for .civilServant⟩

theorem conflict_employee : GenuineConflict refuse noConsequence :=
  ⟨witness .employee, conflict_for .employee⟩

/-- The conflict does not depend on how 'najmanje dvije godine' is read. -/
theorem conflict_wide : GenuineConflict refuseWide noConsequence :=
  ⟨witness .civilServant, ⟨by simp [Norm.applies, refuseWide, refuse, witness],
    by simp [Norm.applies, noConsequence, witness], by rintro c ⟨h, h'⟩; cases h; cases h'⟩,
    unsettled_of_order_ne (by simp [refuseWide, refuse, noConsequence, kzSrc, cantonSrc])
      (by simp [refuseWide, refuse]) (by simp [noConsequence])⟩

/-- Control: after rehabilitation nothing collides. -/
theorem no_conflict_if_rehabilitated (s : Situation) (h : s.rehabilitated = true) :
    ¬ GenuineConflictAt refuse noConsequence s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.mpr rfl, h⟩)

/-- Control: a prison sentence is outside čl. 117 st. 2. -/
theorem no_conflict_after_prison (s : Situation) (h : s.sanction = .prison) :
    ¬ GenuineConflictAt refuse noConsequence s :=
  fun hg => hg.1.2.1.1.2.2 h

end BihLaw.Findings.Bih2215CrossCheck
