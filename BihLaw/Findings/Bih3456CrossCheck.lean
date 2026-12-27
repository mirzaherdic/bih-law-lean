import BihLaw.Defeasible

/-!
# BIH-3456, cross-check (MH-2521)

Criminal proceedings and weapons in Tuzlanski kanton.
Written from the articles and the claim alone, before the first module was opened.
After the comparison only the reading at the end was added (`no_conflict_if_zkp_sets_the_day`).
-/

namespace BihLaw.Findings.Bih3456CrossCheck

/-- A natural person before the police authority of the canton, and the criminal case against them. -/
structure Case where
  /-- The person asks for an approval to acquire a weapon. -/
  asksApproval : Bool
  /-- The person holds an approval to acquire, issued and not yet used. -/
  holdsApproval : Bool
  /-- The person owns a registered weapon with its document. -/
  ownsWeapon : Bool
  /-- Weapons of the armed forces, police and other state bodies acquired under special rules (čl. 4 st. 3). -/
  exempt : Bool
  /-- The applicant holds a valid document to hold and carry a weapon and asks for another: the general conditions are proved by
  showing it (čl. 11 st. 9). -/
  provesByDocument : Bool
  /-- Convicted of an offence before (outside the traffic exception). -/
  convictedBefore : Bool
  /-- Another general or special condition is missing, apart from the criminal proceedings and an earlier conviction. -/
  otherConditionMissing : Bool
  /-- 'vodi se krivični postupak': criminal proceedings are running against the person. -/
  proceedingsRun : Bool
  /-- They run before a court of the Federation, under its procedure law (čl. 1 of that law). -/
  federationCourt : Bool
  indictmentConfirmed : Bool
  /-- 'donesena osuđujuća presuda', final or not. -/
  convictingJudgment : Bool
  /-- An offence against the safety of public traffic. -/
  trafficOffence : Bool
  /-- That offence was committed 'iz nehata' and caused 'tjelesnu povredu ili materijalnu štetu'. -/
  negligentWithHarm : Bool
  /-- The facts of the decision are established or made probable (čl. 50 st. 2). -/
  factsProbable : Bool
  /-- The heaviest prison sentence laid down for the offence, in months; 0 when only a fine is laid down. -/
  maxPrisonMonths : Nat
  /-- A fine is laid down as the main penalty. -/
  fineAsMainPenalty : Bool

/-- What the police authority does. -/
structure Decision where
  refuses : Bool
  withdrawsApproval : Bool
  takesWeapon : Bool

def cantonLaw (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o oružju i municiji",
    gazette := "Službene novine Tuzlanskog kantona 3/25, 10/26", article }

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article }

/-- 'osim za kaznena djela protiv sigurnosti javnog prometa učinjena iz nehata, koja za posljedicu imaju tjelesnu povredu ili
materijalnu štetu'. -/
def TrafficException (s : Case) : Prop := s.trafficOffence = true ∧ s.negligentWithHarm = true

/-- Proceedings that count against the person. -/
def ProceedingsBar (s : Case) : Prop := s.proceedingsRun = true ∧ ¬ TrafficException s

/-- Čl. 10 st. 2 tač. d: "da nije osuđivana za kazneno djelo ili da se protiv iste osobe ne vodi kazneni postupak, osim za kaznena
djela protiv sigurnosti javnog prometa učinjena iz nehata, …". Read as two conditions, both needed (see `cantonNormLiteral`). -/
def ConditionMissing (s : Case) : Prop := s.convictedBefore = true ∨ ProceedingsBar s

/-- The offences of the second sentence of čl. 19: 'krivičnim djelima s propisanom kaznom zatvora do pet godina ili
novčanom kaznom kao glavnom kaznom'. -/
def LightOffence (s : Case) : Prop :=
  (0 < s.maxPrisonMonths ∧ s.maxPrisonMonths ≤ 60) ∨ (s.maxPrisonMonths = 0 ∧ s.fineAsMainPenalty = true)

/-- When the consequences of launched proceedings have begun under čl. 19. -/
def ConsequencesBegun (s : Case) : Prop :=
  (LightOffence s ∧ s.convictingJudgment = true) ∨ (¬ LightOffence s ∧ s.indictmentConfirmed = true)

/-! ## The norms -/

/-- Čl. 10 st. 1: "Nadležna policijska uprava izdat će fizičkoj osobi odobrenje … ukoliko ispunjava opće i posebne uvjete", so čl. 23:
"će se odbiti rješenjem ako podnositelj zahtjeva ne ispunjava uvjete iz članka 10."; čl. 22 st. 3: "Odobrenje iz stavka (1) ovog članka,
će se ukinuti ako fizička osoba prestane ispunjavati uvjete iz članka 10."; čl. 48 st. 2: "Vatreno oružje, bitni dijelovi, municija i
isprave o oružju oduzimaju se od vlasnika oružja ako prestane ispunjavati uvjete iz članka 10.".
Conditions: a natural person, weapon of category B, tač. d not met, and a request, an approval or a weapon. A request
proved by a document under čl. 11 st. 9 is left out of the refusal. -/
def cantonNorm : Norm Case Decision where
  source := cantonLaw "čl. 10 st. 1; čl. 10 st. 2 tač. d; čl. 22 st. 3; čl. 23; čl. 48 st. 2"
  scope s := ConditionMissing s ∧ (s.asksApproval = true ∨ s.holdsApproval = true ∨ s.ownsWeapon = true)
  exceptions := [⟨cantonLaw "čl. 4 st. 3", fun s => s.exempt = true⟩]
  deontic := .duty fun s d =>
    (s.asksApproval = true ∧ s.provesByDocument = false → d.refuses = true) ∧ (s.holdsApproval = true → d.withdrawsApproval = true) ∧
      (s.ownsWeapon = true → d.takesWeapon = true)

/-- Čl. 19: "Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava, ove posljedice,
ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima s propisanom
kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od dana kad je donesena
osuđujuća presuda, bez obzira na to je li postala pravomoćna."
Conditions: proceedings under this law, and a provision that ties a restriction to them (here the canton's, for this person).
Before the day named, whoever applies that provision may not restrict the right because of the proceedings; a restriction on
another ground (an earlier conviction, another missing condition) stays free. The proviso speaks of this law only, and no
other article of it on weapons was found, so it yields to no cantonal law. -/
def consequencesNorm : Norm Case Decision where
  source := zkp "čl. 19"
  scope s := s.federationCourt = true ∧ ProceedingsBar s
  deontic := .duty fun s d =>
    ¬ ConsequencesBegun s → s.otherConditionMissing = false → s.convictedBefore = false →
      d.refuses = false ∧ d.withdrawsApproval = false ∧ d.takesWeapon = false

/-! ## The conflict -/

/-- The indictment for an offence outside traffic, punishable by up to three years, is confirmed, so proceedings run on any
reading of 'vodi se'; no judgment has been given. The person was never convicted and meets every other condition. -/
def witness (asks holds owns : Bool) : Case :=
  { asksApproval := asks, holdsApproval := holds, ownsWeapon := owns, exempt := false, provesByDocument := false, convictedBefore := false,
    otherConditionMissing := false, proceedingsRun := true, federationCourt := true, indictmentConfirmed := true,
    convictingJudgment := false, trafficOffence := false, negligentWithHarm := false, factsProbable := true, maxPrisonMonths := 36,
    fineAsMainPenalty := false }

theorem bar (a h o : Bool) : ProceedingsBar (witness a h o) :=
  ⟨rfl, by simp [TrafficException, witness]⟩

theorem not_begun (a h o : Bool) : ¬ ConsequencesBegun (witness a h o) := by
  simp [ConsequencesBegun, LightOffence, witness]

theorem canton_applies (a h o : Bool) (hs : a = true ∨ h = true ∨ o = true) : cantonNorm.applies (witness a h o) :=
  ⟨⟨Or.inr (bar a h o), hs⟩, by
    intro e he hx
    cases List.mem_singleton.1 he
    exact absurd hx (by simp [witness])⟩

theorem zkp_applies (a h o : Bool) : consequencesNorm.applies (witness a h o) :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, bar a h o⟩

theorem unsettled : ¬ Settled cantonNorm consequencesNorm ∧ ¬ Settled consequencesNorm cantonNorm :=
  unsettled_of_order_ne (by simp [cantonNorm, consequencesNorm, cantonLaw, zkp]) id id

/-- **BIH-3456, second formalization.** The person of `witness` holds an approval to acquire a weapon. The canton's law orders the
police to withdraw it because proceedings run; čl. 19 lets that consequence begin only with a convicting judgment. -/
theorem conflict : GenuineConflict cantonNorm consequencesNorm :=
  ⟨witness false true false,
    ⟨canton_applies _ _ _ (by simp), zkp_applies _ _ _, by
      rintro d ⟨hc, hz⟩
      have h1 := hc.2.1 rfl
      have h2 := (hz (not_begun _ _ _) rfl rfl).2.1
      rw [h1] at h2
      cases h2⟩,
    unsettled⟩

/-- The same where a new approval is asked for: it must be refused, and may not be refused on this ground. -/
theorem conflict_refusal : GenuineConflict cantonNorm consequencesNorm :=
  ⟨witness true false false,
    ⟨canton_applies _ _ _ (by simp), zkp_applies _ _ _, by
      rintro d ⟨hc, hz⟩
      have h1 := hc.1 ⟨rfl, rfl⟩
      have h2 := (hz (not_begun _ _ _) rfl rfl).1
      rw [h1] at h2
      cases h2⟩,
    unsettled⟩

/-- The same for a weapon already held and its document. -/
theorem conflict_weapon : GenuineConflict cantonNorm consequencesNorm :=
  ⟨witness false false true,
    ⟨canton_applies _ _ _ (by simp), zkp_applies _ _ _, by
      rintro d ⟨hc, hz⟩
      have h1 := hc.2.2 rfl
      have h2 := (hz (not_begun _ _ _) rfl rfl).2.2
      rw [h1] at h2
      cases h2⟩,
    unsettled⟩

/-! ### The literal 'ili'

'da nije osuđivan … ili da se protiv lica ne vodi krivični postupak', read word for word, is met by whoever was never convicted,
so running proceedings alone would not count. Čl. 11 st. 6 asks every applicant for
both the certificate of no conviction and that of no proceedings. The condition is therefore read as two that must
both be met. On the literal reading a collision needs a person who was convicted before: only the new
proceedings take the condition from them, so the restriction is again a consequence of the proceedings. -/

def ConditionMissingLiteral (s : Case) : Prop := s.convictedBefore = true ∧ ProceedingsBar s

def cantonNormLiteral : Norm Case Decision :=
  { cantonNorm with
    scope := fun s => ConditionMissingLiteral s ∧ (s.asksApproval = true ∨ s.holdsApproval = true ∨ s.ownsWeapon = true) }

/-- On the literal reading an earlier conviction is no ground of its own, so čl. 19 leaves only the other conditions free. -/
def consequencesNormLiteral : Norm Case Decision :=
  { consequencesNorm with
    deontic := .duty fun s d => ¬ ConsequencesBegun s → s.otherConditionMissing = false →
      d.refuses = false ∧ d.withdrawsApproval = false ∧ d.takesWeapon = false }

/-- Control: for the never convicted person of `witness` the literal reading leaves the canton's norm without effect. -/
theorem literal_spares_never_convicted (a h o : Bool) : ¬ cantonNormLiteral.applies (witness a h o) := by
  intro hx
  exact absurd hx.1.1.1 (by simp [witness])

theorem conflict_literal : GenuineConflict cantonNormLiteral consequencesNormLiteral :=
  ⟨{ witness false true false with convictedBefore := true },
    ⟨⟨⟨⟨rfl, bar false true false⟩, Or.inr (Or.inl rfl)⟩, by
        intro e he hx
        cases List.mem_singleton.1 he
        exact absurd hx (by simp [witness])⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, bar false true false⟩, by
      rintro d ⟨hc, hz⟩
      have h1 := hc.2.1 rfl
      have h2 := (hz (not_begun false true false) rfl).2.1
      rw [h1] at h2
      cases h2⟩,
    unsettled_of_order_ne (by simp [cantonNormLiteral, consequencesNormLiteral, cantonNorm, consequencesNorm, cantonLaw, zkp]) id id⟩

/-- Čl. 50 st. 2: "Oružje, bitni dijelovi, municija i isprave o oružju će se privremeno oduzeti odmah i prije okončanja
upravnog, prekršajnog ili kaznenog postupka za kaznena djela i prekršaje iz članka 10. stavak (2) točke d) i e) ovog
zakona ili ako …, a postojanje činjenica na kojima se zasniva rješenje je utvrđeno ili su učinjene vjerojatnim." Its first case,
with the facts made out: proceedings for an offence of tač. d run and have not ended. -/
def temporaryNorm : Norm Case Decision where
  source := cantonLaw "čl. 50 st. 2"
  scope s := ProceedingsBar s ∧ s.ownsWeapon = true ∧ s.factsProbable = true
  exceptions := [⟨cantonLaw "čl. 4 st. 3", fun s => s.exempt = true⟩]
  deontic := .duty fun _ d => d.takesWeapon = true

/-- The temporary taking collides with čl. 19 in the same way. -/
theorem conflict_temporary : GenuineConflict temporaryNorm consequencesNorm :=
  ⟨witness false false true,
    ⟨⟨⟨bar _ _ _, rfl, rfl⟩, by
        intro e he hx
        cases List.mem_singleton.1 he
        exact absurd hx (by simp [witness])⟩,
      zkp_applies _ _ _, by
      rintro d ⟨hc, hz⟩
      have h1 : d.takesWeapon = true := hc
      have h2 := (hz (not_begun _ _ _) rfl rfl).2.2
      rw [h1] at h2
      cases h2⟩,
    unsettled_of_order_ne (by simp [temporaryNorm, consequencesNorm, cantonLaw, zkp]) id id⟩

/-! ## Controls: the readings on which nothing collides -/

/-- Control: once the convicting judgment for a light offence is given (or, for a heavier one, the indictment confirmed),
both norms can be met by restricting. -/
theorem no_collision_once_begun (s : Case) (h : ConsequencesBegun s) : ¬ Collide cantonNorm consequencesNorm s := by
  rintro ⟨_, _, hcl⟩
  exact hcl ⟨true, true, true⟩ ⟨by simp, fun hn => absurd h hn⟩

/-- Čl. 19 read as speaking only to those who act in the criminal case itself (čl. 1: courts, prosecutor and other
participants 'kada postupaju u krivičnim stvarima'), or as not covering a condition for a weapon: then it binds no police
authority that decides on weapons. Not so read here: the article speaks of restrictions 'propisano' anywhere, and such
consequences are applied by other bodies than the criminal court; čl. 2 st. 2 protects 'druga prava' of the accused too. -/
def consequencesNormNarrow : Norm Case Decision :=
  { consequencesNorm with scope := fun _ => False }

theorem no_collision_if_narrow (s : Case) : ¬ Collide cantonNorm consequencesNormNarrow s :=
  fun h => h.2.1.1

/-! ### Added in the comparison: čl. 19 gives the first day

The condition says only that proceedings are not running ('ne vodi') and names no day and no stage. Čl. 19 is written for a provision that ties a
restriction to the proceedings, and says from which day it begins. Read together, the canton orders the restriction and čl. 19
gives its first day. The blind text did not weigh this reading; the words do not decide against it. -/

def cantonNormFromTheDay : Norm Case Decision :=
  { cantonNorm with
    scope := fun s => cantonNorm.scope s ∧ (s.convictedBefore = false → s.otherConditionMissing = false → ConsequencesBegun s) }

/-- Control: on that reading the two laws complete each other and nothing collides. -/
theorem no_conflict_if_zkp_sets_the_day : ¬ GenuineConflict cantonNormFromTheDay consequencesNorm := by
  rintro ⟨s, ⟨ha, _, hcl⟩, _⟩
  exact hcl ⟨true, true, true⟩ ⟨by simp, fun hn ho hc => absurd (ha.1.2 hc ho) hn⟩

/-- Čl. 50 st. 2 is not open to that reading: 'odmah' names the time itself. What the reading would make of it, the taking only
from the convicting judgment, contradicts the word; `conflict_temporary` therefore stands on its own. -/
theorem conflict_temporary_whatever_the_day_of_the_others :
    GenuineConflict temporaryNorm consequencesNorm ∧ ¬ GenuineConflict cantonNormFromTheDay consequencesNorm :=
  ⟨conflict_temporary, no_conflict_if_zkp_sets_the_day⟩

end BihLaw.Findings.Bih3456CrossCheck
