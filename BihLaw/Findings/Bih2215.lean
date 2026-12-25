import BihLaw.Findings.Bih1792

/-!
# BIH-2215: a person given a suspended sentence may not enter the civil service of Kanton 10 until rehabilitated (Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji čl. 35 st. 1 tač. h, čl. 89 st. 1 tač. h) vs no legal consequence can follow a suspended sentence (FBiH Krivični zakon čl. 117 st. 2)

Formalized in MH-1602. The sanctions, the deletion of a conviction and the readings of the common questions are those of BIH-1792
(`BihLaw/Findings/Bih1792.lean`); the conflict is of another kind, a duty against a duty.

**The federal law** ("KZ"): Krivični zakon Federacije Bosne i Hercegovine, 36/03 with its amendments to 58/25 (applied in `corpus/`), in force 1. 8. 2003.
* čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana kazna, sudska opomena ili uvjetna osuda ili
  kad je učinitelj oslobođen kazne.'
* čl. 118 st. 2: 'Pravne posljedice osude koje se sastoje u zabrani sticanja određenih prava jesu: a) zabrana vršenja određenih poslova ili funkcija u organima
  vlasti …; b) zabrana sticanja određenih zvanja, poziva ili zanimanja …'
* čl. 121, 'Rehabilitacija', st. 1: 'Poslije izdržane, oproštene ili zastarjele kazne zatvora ili kazne dugotrajnog zatvora, osuđene osobe uživaju sva prava …'
* čl. 125 st. 1 tač. b: a suspended sentence is deleted one year after the probation; st. 7: the person then counts as not convicted.
* čl. 14 st. 2: the general part applies to children over 14 and younger adults 'osim ako posebnim zakonom nije drukčije propisano'.

**The cantonal law.** Narodne novine Hercegbosanske županije 1/14 (13. 1. 2014), 5/16, 1/22, 10/22, in force on the eighth day after publication, 21. 1. 2014
(čl. 119).
* čl. 35 st. 1: 'Da bi određena osoba mogla biti primljena u radni odnos i postavljena na radno mjesto državnog službenika, mora ispunjavati sljedeće opće
  uvjete: … h) u državnu službu ne mogu biti primljene osobe protiv kojih se vodi kazneni postupak ili koje su osuđene za kaznena djela za koje je propisana
  kazna od najmanje dvije godine zatvora prema domaćem ili međunarodnom pravu za kaznena djela protiv života i tijela, čovječnosti, morala, javnog ili
  privatnog vlasništva, javne uprave i javnog interesa ili zbog pronevjere u javnom sektoru, osim ako je nastupila rehabilitacija prema posebnom zakonu.'
* čl. 89 st. 1 tač. h: the same words for a 'namještenik'.

**The questions, judged for these provisions.**
1. *A legal consequence? Yes*, as in BIH-1792: a law closes work in bodies of authority because of a conviction, and no body weighs repute or fitness. On the
   other reading nothing collides (`no_conflict_if_not_consequence`).
2. *'osuđene' after a suspended sentence? Yes.* The provision speaks of persons convicted of an offence, not of a punishment imposed; KZ čl. 62 st. 1 itself calls
   a person given a suspended sentence 'osuđeni'. If it meant prison only, nothing would collide (`no_collision_after_prison`).
3. *'propisana kazna od najmanje dvije godine'* looks at the punishment laid down for the offence, and can mean its highest or its least measure
   (`OffenceReading`). The witness's offence has a least measure of two years, so the conflict stands on both (`conflict_on_either_reading`).
4. *'osim ako je nastupila rehabilitacija prema posebnom zakonu'* is an exception (`rehabilitated`). KZ gives rehabilitation after prison (čl. 121) and through the
   deletion of the conviction (čl. 125, in the same chapter). After a suspended sentence only the second can come, a year after the probation. If a person
   on whom KZ lays no consequence counted as rehabilitated from the start, nothing would collide (`no_conflict_if_rehabilitated_at_once`); but čl. 121
   st. 1 speaks only of prison, and 'nastupila' asks for something that has happened since.
5. *Cantonal laws*: as in BIH-1792; on the other reading nothing collides (`no_conflict_if_not_addressed`).

Modelling choices.
* Conduct: what the body does in checking the general conditions: whether it excludes the person because of the conviction (`onConviction`) or on another ground
  (`onOtherGround`: a condition not met, a security measure, a better candidate). KZ forbids only the first and the canton orders exactly that.
* KZ čl. 14 st. 2 is an exception of the federal norm.
* Not claimed: the bar during criminal proceedings, and the bar after prison, which ends when KZ ends it.

**Priority.** Two legal orders: neither the special nor the later law prevails. The exception points to a 'poseban zakon' for rehabilitation only; it does not
yield to the Krivični zakon otherwise.
-/

namespace BihLaw.Findings.Bih2215

open BihLaw Bih1792

/-- The prison laid down for an offence, in full months: least and highest measure. -/
structure Range where
  minMonths : Nat
  maxMonths : Nat
  deriving Repr, DecidableEq

/-- A person convicted by a final judgment who applies to the civil service of Kanton 10. -/
structure Applicant where
  /-- Applies for the post of a 'namještenik' (`true`) or of a 'državni službenik' (`false`). -/
  employee : Bool
  /-- An offence 'protiv života i tijela, čovječnosti, morala, javnog ili privatnog vlasništva, javne uprave i javnog interesa ili zbog pronevjere u javnom
  sektoru'. -/
  listedOffence : Bool
  range : Range
  /-- The conviction: the sanction and what decides on its deletion (KZ čl. 125). Its `post` field plays no part. -/
  conviction : Case
  /-- A child over 14 or a younger adult for whom a special law provides otherwise (KZ čl. 14 st. 2). -/
  specialLawForYoung : Bool
  deriving Repr

/-- What the body does in checking the conditions. -/
structure Check where
  /-- Excludes the person because of the conviction. -/
  onConviction : Bool
  /-- Excludes the person on another ground. -/
  onOtherGround : Bool
  deriving Repr, DecidableEq

/-- KZ čl. 14 st. 2: 'osim ako posebnim zakonom nije drukčije propisano'. -/
def young : Exception Applicant :=
  { source := federalSource "čl. 14 st. 2", holds := fun a => a.specialLawForYoung = true }

/-- KZ čl. 117 st. 2 with čl. 118 st. 2 (quoted above), under a reading of the common questions. Conditions: a fine, a court admonition, a suspended sentence or a
remitted punishment. Exception: čl. 14 st. 2. Compliant: the person is not excluded because of the conviction. -/
def federalUnder (r : Reading) : Norm Applicant Check :=
  { source := federalSource "čl. 117 st. 2"
    enacted := 20030801
    scope := fun a => r.addressesCantons = true ∧ r.isConsequence = true ∧ a.conviction.sanction.NoConsequence
    exceptions := [young]
    deontic := .duty fun _ k => k.onConviction = false }

def federal : Norm Applicant Check := federalUnder taken

/-- How 'kaznena djela za koja je propisana kazna od najmanje dvije godine zatvora' is read. -/
inductive OffenceReading where
  /-- At least two years can be imposed. -/
  | highest
  /-- No less than two years is laid down. -/
  | least
  deriving Repr, DecidableEq

def OffenceReading.Covers : OffenceReading → Range → Prop
  | .highest, o => 24 ≤ o.maxMonths
  | .least, o => 24 ≤ o.minMonths

/-- Rehabilitation under KZ: the conviction is deleted (čl. 125 st. 7), or a sentence of prison is served, remitted or time-barred (čl. 121 st. 1; whether a
consequence still runs is left aside, in favour of no conflict). -/
def Rehabilitated (a : Applicant) : Prop :=
  a.conviction.Deleted ∨ (a.conviction.sanction.IsPrison ∧ ∃ t, a.conviction.monthsSince = some t)

/-- 'osim ako je nastupila rehabilitacija prema posebnom zakonu', under a meaning `R` of rehabilitation. -/
def rehabilitatedException (src : Source) (R : Applicant → Prop) : Exception Applicant := { source := src, holds := R }

/-- The bar (quoted above). Conditions: the post `employee` names; convicted, a court admonition left out as in BIH-1792; a listed offence; a punishment the
reading covers. Exception: rehabilitation. Compliant: the person is excluded because of the conviction. -/
def serviceBar (article : String) (employee : Bool) (r : OffenceReading) (R : Applicant → Prop) : Norm Applicant Check :=
  let src : Source :=
    { jurisdiction := .canton "10", rank := .law,
      act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji",
      gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22", article := article }
  { source := src
    enacted := 20140121
    scope := fun a => a.employee = employee ∧ Convicted a.conviction.sanction ∧ a.listedOffence = true ∧ r.Covers a.range
    exceptions := [rehabilitatedException src R]
    deontic := .duty fun _ k => k.onConviction = true }

/-- K10 čl. 35 st. 1 tač. h: civil servants. -/
def cl35 (r : OffenceReading) : Norm Applicant Check := serviceBar "čl. 35 st. 1 tač. h" false r Rehabilitated

/-- K10 čl. 89 st. 1 tač. h: employees. -/
def cl89 (r : OffenceReading) : Norm Applicant Check := serviceBar "čl. 89 st. 1 tač. h" true r Rehabilitated

/-- Every applicant convicted of a listed offence with a fine, a suspended sentence or a remitted punishment, not deleted and under no special law for the
young, is a case of the conflict. -/
theorem genuineAt (article : String) (r : OffenceReading) (a : Applicant) (hs : a.conviction.sanction.NoConsequence)
    (hc : Convicted a.conviction.sanction) (hl : a.listedOffence = true) (hr : r.Covers a.range) (hd : ¬ a.conviction.Deleted)
    (hy : a.specialLawForYoung = false) : GenuineConflictAt federal (serviceBar article a.employee r Rehabilitated) a := by
  refine ⟨⟨⟨⟨rfl, rfl, hs⟩, ?_⟩, ⟨⟨rfl, hc, hl, hr⟩, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ .canton "10"; exact Jurisdiction.noConfusion) id id⟩
  · intro e he
    simp only [federal, federalUnder, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact fun h => Bool.false_ne_true (hy.symm.trans h)
  · intro e he
    simp only [serviceBar, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    rintro (h | ⟨hp, _⟩)
    · exact hd h
    · cases hq : a.conviction.sanction <;> simp_all [Sanction.NoConsequence, Sanction.IsPrison]
  · intro k hk
    have h1 : k.onConviction = false := hk.1
    have h2 : k.onConviction = true := hk.2
    exact Bool.false_ne_true (h1.symm.trans h2)

/-- KZ čl. 172 st. 4 with st. 2: grievous bodily injury of a member of the family, 'kaznom zatvora od dvije do deset godina'. The least measure can be mitigated to
six months (čl. 51 st. 1 tač. c), so a suspended sentence is open (čl. 62 st. 3, 4). -/
def grievousInjury : Range := ⟨24, 120⟩

/-- An adult given a suspended sentence for it, the probation still running. -/
def onProbation (employee : Bool) : Applicant :=
  { employee := employee, listedOffence := true, range := grievousInjury, specialLawForYoung := false
    conviction := { post := .policeEntry, sanction := .suspended, monthsSince := none, deletionBlocked := false, deletedByCourt := false,
                    consequenceEndedByCourt := false, securityMeasure := false, eligible := true } }

theorem onProbation_not_deleted (b : Bool) : ¬ (onProbation b).conviction.Deleted := fun ⟨_, _, ht, _⟩ => Option.noConfusion ht

theorem conflict_on_either_reading (r : OffenceReading) : GenuineConflict federal (cl35 r) :=
  ⟨onProbation false, genuineAt _ r (onProbation false) trivial (by simp [Convicted, onProbation]) rfl
    (by cases r <;> simp [OffenceReading.Covers, onProbation, grievousInjury]) (onProbation_not_deleted _) rfl⟩

/-- The witness in words: an adult was given a suspended sentence last year for a grievous bodily injury of a relative, an offence punishable by two to ten years,
and applies for a post of a civil servant while the probation runs. Čl. 35 st. 1 tač. h orders the body to exclude them because of the conviction; no
rehabilitation has come, since the conviction is deleted only a year after the probation. KZ čl. 117 st. 2 lets no legal consequence, a ban on work in bodies
of authority among them, follow a suspended sentence. -/
theorem conflict : GenuineConflict federal (cl35 .highest) := conflict_on_either_reading .highest

/-- The same for a post of a 'namještenik'. -/
theorem conflict_employee (r : OffenceReading) : GenuineConflict federal (cl89 r) :=
  ⟨onProbation true, genuineAt _ r (onProbation true) trivial (by simp [Convicted, onProbation]) rfl
    (by cases r <;> simp [OffenceReading.Covers, onProbation, grievousInjury]) (onProbation_not_deleted _) rfl⟩

/-! ## Where nothing collides, and the readings not taken -/

/-- After prison KZ čl. 117 st. 2 does not speak and nothing collides. -/
theorem no_collision_after_prison {a : Applicant} (n : Norm Applicant Check) (hp : a.conviction.sanction.IsPrison) : ¬ Collide federal n a := by
  rintro ⟨hf, _⟩
  have h1 : a.conviction.sanction.NoConsequence := hf.1.2.2
  cases hs : a.conviction.sanction <;> simp_all [Sanction.NoConsequence, Sanction.IsPrison]

/-- If a person on whom KZ lays no consequence counted as rehabilitated from the start, nothing would collide. -/
theorem no_conflict_if_rehabilitated_at_once (article : String) (b : Bool) (r : OffenceReading) :
    ¬ GenuineConflict federal (serviceBar article b r fun a => a.conviction.sanction.NoConsequence) :=
  fun ⟨_, h, _⟩ => h.2.1.2 _ (by simp only [serviceBar, List.mem_cons, List.not_mem_nil, or_false]; rfl) h.1.1.2.2

/-- If the bar were no legal consequence of the conviction, nothing would collide. -/
theorem no_conflict_if_not_consequence (b : Bool) (n : Norm Applicant Check) : ¬ GenuineConflict (federalUnder ⟨false, b⟩) n :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.2.1

/-- If the general part did not address cantonal laws, nothing would collide. -/
theorem no_conflict_if_not_addressed (b : Bool) (n : Norm Applicant Check) : ¬ GenuineConflict (federalUnder ⟨b, false⟩) n :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1

end BihLaw.Findings.Bih2215
