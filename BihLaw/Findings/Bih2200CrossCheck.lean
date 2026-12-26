import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2200, cross-check (MH-1946)

Second formalization, written without reading `BihLaw.Findings.Bih2200` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1946 and the texts in `corpus/canton-tuzlanski/zakon-o-policijskim-sluzbenicima-tuzlanskog-kantona/`
(Zakon o policijskim službenicima Tuzlanskog kantona, Službene novine Tuzlanskog kantona 7/22 – prečišćeni tekst, 17/23, 10/26) and
`corpus/fbih/krivicni-zakon-federacije-bosne-i-hercegovine/` (Krivični zakon FBiH, "KZ", as amended to 58/25).

**The texts.**

* čl. 52 tač. f: a person employed as a police officer must meet the condition "da protiv nje nije pokrenut kazneni postupak i da nije izrečena
  pravomoćna kazna zatvora za kazneno djelo, osim za kaznena djela protiv sigurnosti prometa …".
* čl. 53 st. 1 tač. b: a candidate must be worthy: "Nije dostojna za obavljanje policijskih poslova osoba … koja je
  pravomoćnom presudom osuđena za kazneno djelo počinjeno iz koristoljublja ili nečasnih pobuda; osoba koja je
  osuđena zbog kaznenog djela ugrožavanja prometa na putevima učinjeno pod dejstvom alkohola, droge ili drugih
  psihoaktivnih materija; …".
* čl. 51 st. 1: the police body "osigurava da se kandidati koji ne ispunjavaju uvjete isključe iz procesa odabira".
* KZ čl. 14 st. 1: "Odredbe Općeg dijela ovog zakona primjenjuju se prema učiniteljima svih krivičnih djela
  propisanih zakonima u Federaciji." So the convictions meant are those for offences of the laws in the Federation.
* KZ čl. 117 st. 1: "Osude za određena krivična djela mogu imati za pravnu posljedicu prestanak ili gubitak određenih
  prava ili zabranu sticanja određenih prava."; st. 2: "Pravne posljedice osude ne mogu nastupiti kad je za krivično
  djelo učinitelju izrečena novčana kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne."
* KZ čl. 118 st. 2: such consequences are "a) zabrana vršenja određenih poslova ili funkcija u organima vlasti …; b)
  zabrana sticanja određenih zvanja, poziva ili zanimanja ili unapređenja u službi".
* KZ čl. 119 st. 2: "Pravne posljedice osude koje se sastoje u zabrani sticanja određenih prava traju najduže deset
  godina od dana izdržane, oproštene ili zastarjele kazne, ako za pojedine pravne posljedice nije zakonom propisano
  kraće trajanje."
* KZ čl. 121 st. 1: "Poslije izdržane, oproštene ili zastarjele kazne zatvora ili kazne dugotrajnog zatvora, osuđene
  osobe uživaju sva prava utvrđena ustavom, zakonom i drugim propisima i mogu sticati sva prava, osim onih koja su im
  ograničena sigurnosnom mjerom ili nastupanjem pravne posljedice osude."
* KZ čl. 125 st. 1 tač. f: a sentence of over five to ten years is erased fifteen years after the punishment; st. 7:
  "Brisanjem osude … počinitelj krivičnog djela smatra se neosuđivanim."

**The norms.** The conduct is how the police body treats the candidate because of the conviction: it excludes the
candidate or it does not. The candidate's other conditions (age, schooling, health, clearance) are therefore not
part of either norm.

* *Duty* (canton): exclude a candidate finally convicted of an offence committed for gain, or of endangering road
  traffic under alcohol or drugs (čl. 53 st. 1 tač. b, whatever the sentence), or finally sentenced to prison for an offence
  other than one against traffic safety (čl. 52 tač. f).
  It names no limit of time and no kind of sentence beyond those words. A conviction erased under
  KZ čl. 125 counts as none (st. 7), written as an exception because another act makes it.
* *Permission* (KZ čl. 121 st. 1 with čl. 119 st. 2 and čl. 117 st. 2): the convicted person may acquire every right, so entry into
  the police as well, once no security measure and no legal consequence of the conviction restricts it. After a prison
  sentence no consequence can last more than ten years from its end. After a suspended sentence, a fine, a court warning or a release from punishment none arises at all.

**Reading the bar as a legal consequence.** The cantonal law does not use the words 'pravna posljedica osude'. A rule
of law that keeps a convicted person out of an occupation or service because of the conviction is what čl. 117 st. 1
and čl. 118 st. 2 tač. a and b describe. If it were not one, čl. 121 st. 1 would leave it no room even within the ten
years, since only a security measure or a legal consequence may restrict a convicted person after a prison sentence:
`conflict_if_not_a_consequence` proves the collision on that reading too. For a suspended sentence the conflict does rest on this reading.

**Left out, without effect on the witness.** A shorter limit laid down by law, the court's power to end a consequence
after three years (čl. 120 st. 2), amnesty and pardon: each only widens the permission.
The unworthiness clause also names 'nečasne pobude' (an open judgment), misdemeanours and past conduct, and both articles
name pending proceedings: other grounds, which only add cases to the duty.

**Priority.** A cantonal law and a law of the Federation: two legal orders in this framework, no clause of either
gives way to the other. The ten years are a limit for whoever lays a consequence down ('mogu se propisati samo
zakonom', čl. 117 st. 3), cantonal laws included (čl. 2 st. 1 counts them as criminal legislation where they hold
such rules).
-/

namespace BihLaw.Findings.Bih2200CrossCheck

open BihLaw

/-- What the final judgment imposed. -/
inductive Sanction where
  /-- a prison sentence or long-term imprisonment, in months -/
  | prison (months : Nat)
  | suspendedSentence
  | fine
  | courtWarning
  | releasedFromPunishment
  deriving DecidableEq, Repr

/-- A person who applies to enter the police, and that person's one conviction. -/
structure Situation where
  /-- a candidate for employment as a police officer in the canton's police body -/
  candidate : Bool
  /-- convicted by a final judgment for a criminal offence -/
  finallyConvicted : Bool
  /-- the offence is one of the laws in the Federation (KZ čl. 14 st. 1) -/
  offenceOfFederationLaws : Bool
  sanction : Sanction
  /-- the judgment found the offence committed for gain ('iz koristoljublja') -/
  forGain : Bool
  /-- endangering road traffic under alcohol, drugs or other psychoactive substances (čl. 53 st. 1 tač. b) -/
  roadEndangermentUnderInfluence : Bool
  /-- an offence against traffic safety (čl. 52 tač. f: 'osim …') -/
  trafficSafetyOffence : Bool
  /-- the prison sentence is served, pardoned or barred by limitation -/
  punishmentEnded : Bool
  /-- whole months since that day -/
  monthsSinceEnd : Nat
  /-- a security measure restricts entry into the police (čl. 121 st. 1) -/
  securityMeasure : Bool
  /-- the conviction is erased (KZ čl. 125) -/
  erased : Bool
  /-- the candidate's age, in months; no norm here uses it, only `witness_possible` -/
  ageMonths : Nat
  deriving DecidableEq, Repr

inductive Conduct where
  | excludedForConviction
  | notExcludedForConviction
  deriving DecidableEq, Repr

def cantonSrc : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o policijskim službenicima Tuzlanskog kantona"
    gazette := "Službene novine Tuzlanskog kantona 7/22 – prečišćeni tekst, 17/23, 10/26"
    article := "čl. 53 st. 1 tač. b; čl. 52 tač. f" }

def kzSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

def isPrison : Sanction → Prop
  | .prison _ => True
  | _ => False

/-- The convictions the cantonal provision names. čl. 53 st. 1 tač. b: for gain, or endangering road traffic under the influence,
whatever the sentence; čl. 52 tač. f: a prison sentence, traffic offences excepted. -/
def Caught (s : Situation) : Prop :=
  s.forGain = true ∨ s.roadEndangermentUnderInfluence = true ∨
    (isPrison s.sanction ∧ s.trafficSafetyOffence = false)

/-- čl. 53 st. 1 tač. b and čl. 52 tač. f, with the rule that candidates who do not meet the conditions are excluded
(čl. 51 st. 1). -/
def exclude : Norm Situation Conduct :=
  { source := cantonSrc
    scope := fun s => s.candidate = true ∧ s.finallyConvicted = true ∧ Caught s
    exceptions := [{ source := kzSrc "čl. 125 st. 7", holds := fun s => s.erased = true }]
    deontic := .duty fun _ c => c = .excludedForConviction }

/-- No legal consequence of the conviction can still run: none arises (čl. 117 st. 2), or the prison sentence ended more
than ten years ago (čl. 119 st. 2). -/
def NoConsequence (s : Situation) : Prop :=
  ¬ isPrison s.sanction ∨ (isPrison s.sanction ∧ s.punishmentEnded = true ∧ 120 < s.monthsSinceEnd)

/-- KZ čl. 121 st. 1, "osuđene osobe … mogu sticati sva prava, osim onih koja su im ograničena sigurnosnom mjerom ili
nastupanjem pravne posljedice osude", with the limits on such consequences. -/
def mayEnter : Norm Situation Conduct :=
  { source := kzSrc "čl. 121 st. 1; čl. 119 st. 2; čl. 117 st. 2"
    scope := fun s => s.finallyConvicted = true ∧ s.offenceOfFederationLaws = true ∧
      s.securityMeasure = false ∧ NoConsequence s
    deontic := .permission fun _ c => c = .notExcludedForConviction }

/-- A candidate aged 34 and a half for the rank of junior inspector (open to 35), sentenced to five years and one month
for theft committed in a group (KZ čl. 287 st. 4, one to eight years), who finished serving the sentence ten years and one
month ago. The sentence began at the age of 19, and the conviction is erased only after fifteen years. -/
def witness : Situation :=
  { candidate := true
    finallyConvicted := true
    offenceOfFederationLaws := true
    sanction := .prison 61
    forGain := true
    roadEndangermentUnderInfluence := false
    trafficSafetyOffence := false
    punishmentEnded := true
    monthsSinceEnd := 121
    securityMeasure := false
    erased := false
    ageMonths := 414 }

/-- The witness can exist: an adult when the sentence began, not yet 35 now, and a sentence of over five years, which is
erased only after 180 months. -/
theorem witness_possible :
    witness.ageMonths < 35 * 12 ∧ 18 * 12 < witness.ageMonths - witness.monthsSinceEnd - 61 ∧
      5 * 12 < 61 ∧ 120 < witness.monthsSinceEnd ∧ witness.monthsSinceEnd < 180 := by
  decide

theorem unsettled : ¬ Settled mayEnter exclude ∧ ¬ Settled exclude mayEnter :=
  unsettled_of_order_ne (by simp [mayEnter, exclude, kzSrc, cantonSrc])
    (by simp [mayEnter]) (by simp [exclude])

theorem clash (s : Situation) : Deontic.Clash mayEnter.deontic exclude.deontic s :=
  ⟨.notExcludedForConviction, rfl, by intro h; cases h⟩

/-- **The conflict.** In the witness the cantonal law shuts the candidate out because of the prison sentence, while under the
KZ every bar that follows from it has ended and the candidate may acquire the right to enter. -/
theorem conflict : GenuineConflict mayEnter exclude :=
  ⟨witness, ⟨by simp [Norm.applies, mayEnter, NoConsequence, isPrison, witness],
    by simp [Norm.applies, exclude, Caught, isPrison, witness], clash _⟩, unsettled⟩

/-- A candidate aged 25 with a suspended sentence, its probation still running, for endangering road traffic while drunk
(KZ čl. 332). The words of čl. 53 st. 1 tač. b name exactly this conviction, so no open term is needed. -/
def suspendedWitness : Situation :=
  { candidate := true
    finallyConvicted := true
    offenceOfFederationLaws := true
    sanction := .suspendedSentence
    forGain := false
    roadEndangermentUnderInfluence := true
    trafficSafetyOffence := true
    punishmentEnded := false
    monthsSinceEnd := 0
    securityMeasure := false
    erased := false
    ageMonths := 300 }

/-- **The conflict after a suspended sentence.** No legal consequence can arise from it (KZ čl. 117 st. 2), yet the
cantonal law shuts the candidate out. -/
theorem conflict_suspended : GenuineConflict mayEnter exclude :=
  ⟨suspendedWitness, ⟨by simp [Norm.applies, mayEnter, NoConsequence, isPrison, suspendedWitness],
    by simp [Norm.applies, exclude, Caught, isPrison, suspendedWitness], clash _⟩, unsettled⟩

/-- The other reading: the bar is a condition of entry and no legal consequence of the conviction. Then čl. 121 st. 1 opens
the right as soon as the prison sentence has ended. -/
def mayEnterAtOnce : Norm Situation Conduct :=
  { source := kzSrc "čl. 121 st. 1"
    scope := fun s => s.finallyConvicted = true ∧ s.offenceOfFederationLaws = true ∧
      s.securityMeasure = false ∧ isPrison s.sanction ∧ s.punishmentEnded = true
    deontic := .permission fun _ c => c = .notExcludedForConviction }

theorem conflict_if_not_a_consequence : GenuineConflict mayEnterAtOnce exclude :=
  ⟨witness, ⟨by simp [Norm.applies, mayEnterAtOnce, isPrison, witness],
    by simp [Norm.applies, exclude, Caught, isPrison, witness], ⟨.notExcludedForConviction, rfl, by intro h; cases h⟩⟩,
    unsettled_of_order_ne (by simp [mayEnterAtOnce, exclude, kzSrc, cantonSrc])
      (by simp [mayEnterAtOnce]) (by simp [exclude])⟩

/-- Control: an erased conviction shuts nobody out, so nothing collides. -/
theorem no_conflict_if_erased (s : Situation) (h : s.erased = true) : ¬ GenuineConflictAt mayEnter exclude s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.mpr rfl, h⟩)

/-- Control: within ten years of the end of a prison sentence the KZ leaves room for the bar. -/
theorem no_conflict_within_ten_years (s : Situation) (hp : isPrison s.sanction) (h : s.monthsSinceEnd ≤ 120) :
    ¬ GenuineConflictAt mayEnter exclude s := by
  intro hg
  have hn : NoConsequence s := hg.1.1.1.2.2.2
  rcases hn with hn | hn
  · exact hn hp
  · exact absurd hn.2.2 (Nat.not_lt.mpr h)

/-! ## Added after the comparison with the first module

The first module asks for one more thing: the candidate must have no security obstacle (čl. 53 st. 1 tač. a, čl. 61 st. 2 of the cantonal law), and the state
Zakon o zaštiti tajnih podataka čl. 59 st. 1 tač. b counts "pravosnažne sudske presude od najmanje tri mjeseca zatvorske kazne" among the
obstacles, without a limit of time. `witness` above has one, so if that is a condition of its own the person stays out
anyway; the witness was also under 21 when sentenced, where a special law may apply (KZ čl. 14 st. 2). The conflict does not
depend on either: `conflict_without_obstacle` adds the condition and rests on an adult sentenced to two months.

`forGain` is kept as a fact the judgment finds; the first module treats that motive as an open term. No theorem here needs it: `witness` is caught by its
prison sentence, `suspendedWitness` and `shortWitness` are not for gain.
-/

/-- State Zakon o zaštiti tajnih podataka čl. 59 st. 1 tač. b: a final sentence of at least three months of prison. -/
def SecurityObstacle (s : Situation) : Prop :=
  match s.sanction with
  | .prison m => 3 ≤ m
  | _ => False

/-- `mayEnter` for candidates without a security obstacle. -/
def mayEnterCleared : Norm Situation Conduct :=
  { mayEnter with scope := fun s => mayEnter.scope s ∧ ¬ SecurityObstacle s }

/-- Two months of prison for light bodily injury (KZ čl. 173 st. 1), served eleven years ago at the age of 23. A later offence, punished
with a fine, stopped the erasure (čl. 125 st. 1 'Pod uslovom da počinitelj … nije ponovo osuđen'). Now 34, for the rank of junior inspector. -/
def shortWitness : Situation :=
  { candidate := true
    finallyConvicted := true
    offenceOfFederationLaws := true
    sanction := .prison 2
    forGain := false
    roadEndangermentUnderInfluence := false
    trafficSafetyOffence := false
    punishmentEnded := true
    monthsSinceEnd := 132
    securityMeasure := false
    erased := false
    ageMonths := 408 }

theorem shortWitness_possible :
    shortWitness.ageMonths < 35 * 12 ∧ 21 * 12 < shortWitness.ageMonths - shortWitness.monthsSinceEnd - 2 := by
  decide

/-- `witness` has a security obstacle. -/
theorem witness_has_obstacle : SecurityObstacle witness := by
  simp [SecurityObstacle, witness]

/-- **The conflict where the absence of a security obstacle is a condition of its own.** -/
theorem conflict_without_obstacle : GenuineConflict mayEnterCleared exclude :=
  ⟨shortWitness, ⟨by simp [Norm.applies, mayEnterCleared, mayEnter, NoConsequence, isPrison, SecurityObstacle, shortWitness],
    by simp [Norm.applies, exclude, Caught, isPrison, shortWitness], ⟨.notExcludedForConviction, rfl, by intro h; cases h⟩⟩,
    unsettled_of_order_ne (by simp [mayEnterCleared, mayEnter, exclude, kzSrc, cantonSrc])
      (by simp [mayEnterCleared, mayEnter]) (by simp [exclude])⟩

/-- The same after a suspended sentence. -/
theorem conflict_suspended_without_obstacle : GenuineConflict mayEnterCleared exclude :=
  ⟨suspendedWitness, ⟨by simp [Norm.applies, mayEnterCleared, mayEnter, NoConsequence, isPrison, SecurityObstacle, suspendedWitness],
    by simp [Norm.applies, exclude, Caught, isPrison, suspendedWitness], ⟨.notExcludedForConviction, rfl, by intro h; cases h⟩⟩,
    unsettled_of_order_ne (by simp [mayEnterCleared, mayEnter, exclude, kzSrc, cantonSrc])
      (by simp [mayEnterCleared, mayEnter]) (by simp [exclude])⟩

end BihLaw.Findings.Bih2200CrossCheck
