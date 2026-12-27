import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3432, cross-check (MH-2520)

Second formalization, written without reading `BihLaw.Findings.Bih3432` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the texts in
`corpus/canton-zenicko-dobojski/zakon-o-nabavljanju-drzanju-i-nosenju-oruzja-i-municije/` (Službene novine Zeničko-dobojskog kantona 9/13 – prečišćeni tekst, 1/14, 13/18) and
`corpus/fbih/zakon-o-krivicnom-postupku-federacije-bosne-i-hercegovine/` (čl. 1, 2, 19, 21, 243).

The weapons law refuses the approval, and takes away the approval or the weapon, while an investigation or criminal
proceedings run. The criminal procedure law lets such consequences begin, for the lighter offences, only with the convicting judgment.

One reading carries the finding: that refusing or taking away an approval or a weapon is an "ograničenje određenih prava" (čl. 19).
For it: the law gives the approval to everyone who meets the conditions, and čl. 2 st. 2 of the ZKP lets a suspect
or accused be limited in "drugim pravima" before a final judgment only under conditions of that law. Against it: the absence
of proceedings may be read as a condition of eligibility, not a limit on a right. `zkp19` takes the reading as a
parameter: `no_collision_if_no_right` shows that without it nothing collides, and `conflict_weapon_held` that it is enough
if keeping a registered weapon one owns is a right.
-/

namespace BihLaw.Findings.Bih3432CrossCheck

/-- The heaviest main penalty prescribed for the offence. -/
inductive Penalty where
  | fine
  | prison (maxYears : Nat)
  deriving DecidableEq

/-- "s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom". -/
def upToFive : Penalty → Prop
  | .fine => True
  | .prison n => n ≤ 5

/-- How far the criminal case has come. `investigation` lasts until the indictment is confirmed. -/
inductive Phase where
  | none | investigation | indictmentConfirmed | convictedNotFinal | convictedFinal
  deriving DecidableEq

/-- Where the proceedings run. `foreignRelevant`: the state of the person's citizenship or residence. -/
inductive Forum where
  | fbihCourt | otherBihCourt | foreignRelevant | foreignOther
  deriving DecidableEq

/-- What the person has when the authority decides. -/
inductive Stage where
  | request
  | approvalHeld
  | weaponHeld
  deriving DecidableEq

/-- `traffic`: an offence against the safety of public traffic, which the law leaves out. -/
inductive Offence where
  | traffic | other
  deriving DecidableEq

/-- A natural person before the authority competent for weapons in the canton. -/
structure Case where
  inCanton : Bool
  /-- A citizen, or a foreigner with permanent residence in BiH (čl. 3 st. 2). -/
  personCovered : Bool
  /-- Serves in a body the law leaves out and acquires, keeps or carries the weapon under that service's rules. -/
  serviceWeapon : Bool
  /-- The weapon is of category B, for which an approval is needed. -/
  categoryB : Bool
  stage : Stage
  offence : Offence
  penalty : Penalty
  phase : Phase
  forum : Forum
  /-- Another ground of the weapons law for the same measure (health, alcohol, a misdemeanour, no justified reason …). -/
  otherGround : Bool
  /-- A provision of the criminal procedure law sets another beginning of the consequences. -/
  zkpSaysOtherwise : Bool
  /-- The request is only for parts of a weapon that already has its papers (čl. 10 st. 7). -/
  partsOnly : Bool

/-- `adverse`: the authority refuses the approval, or takes away what the person holds. -/
structure Conduct where
  adverse : Bool

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o nabavljanju, držanju i nošenju oružja i municije",
    gazette := "Službene novine Zeničko-dobojskog kantona 9/13 – prečišćeni tekst, 1/14, 13/18", article }

def zkpSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20",
    article }

/-- Čl. 8 st. 2 tač. c is not met: "da lice nije osuđivano za krivično djelo, odnosno da se protiv lica ne vodi
istraga ili krivični postupak, osim za krivična djela protiv bezbjednosti javnog saobraćaja". The words name no
court or country. Any phase but `none` fails it, also a conviction. -/
def conditionFails (s : Case) : Prop :=
  s.phase ≠ .none ∧ s.offence ≠ .traffic

/-- ZDK čl. 8 st. 1 with st. 2 tač. c ("izdat će fizičkom licu odobrenje … ukoliko ispunjava opće i posebne uslove")
and čl. 10 st. 2 ("Ukoliko fizičko lice ne ispunjava jedan od uslova … nadležna policijska stanica odbit će
zahtjev") for a request; čl. 23 st. 1 ("Odobrenje … oduzet će se ako poslije izdavanja odobrenja nastupi neki od
razloga iz člana 8. stav (2) tačke b), c), …") for an approval held; čl. 37 st. 1 ("Oružje i municija, kao i oružni
list … oduzet će se uz rješenje ako nastupi neki od razloga iz člana 8. stav (2) tačke b), c), …") for a registered weapon.
Conditions: in the canton (čl. 1 st. 1); a natural person the law covers (čl. 3 st. 2); category B (čl. 10 st. 1,
čl. 12 st. 1); the condition of tač. c fails. Exceptions: service weapons (čl. 1 st. 2); a request for parts only
(čl. 10 st. 7). -/
def weaponsNorm : Norm Case Conduct :=
  { source := cantonSrc "čl. 8 st. 1, st. 2 tač. c; čl. 23 st. 1; čl. 37 st. 1",
    scope := fun s => s.inCanton = true ∧ s.personCovered = true ∧ s.categoryB = true ∧ conditionFails s,
    exceptions := [
      { source := cantonSrc "čl. 1 st. 2", holds := fun s => s.serviceWeapon = true },
      { source := cantonSrc "čl. 10 st. 7", holds := fun s => s.stage = .request ∧ s.partsOnly = true }],
    deontic := .duty fun _ c => c.adverse = true }

/-- When the consequences of čl. 19 begin. First sentence: "nastupaju potvrđivanjem optužnice"; second, for offences
"s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom": "od dana kad je donesena
osuđujuća presuda, bez obzira na to je li postala pravomoćna". -/
def begun (s : Case) : Prop :=
  s.phase = .convictedNotFinal ∨ s.phase = .convictedFinal ∨
    (s.phase = .indictmentConfirmed ∧ ¬ upToFive s.penalty)

/-- FBiH ZKP čl. 19 as a duty of every authority: until the consequences begin, the right is not limited on account
of the proceedings. Conditions: criminal proceedings (or the investigation before them) under this law, čl. 1
("općinski sudovi, kantonalni sudovi i Vrhovni sud Federacije"); a rule that prescribes the limitation as their
consequence (`Zeničko-dobojski`'s does, for the offences it covers); what is limited is a right (`right`, see the module
comment); no other ground for the measure, since a measure on another ground is no consequence of the
proceedings; and the consequences have not begun. Exception: "ako ovim zakonom nije drugačije određeno", a
provision of the ZKP itself (a search of the text found none on weapons or permits). A canton's law is not
"ovaj zakon", so the clause is no `yields` towards it. -/
def zkp19 (right : Stage → Prop) : Norm Case Conduct :=
  { source := zkpSrc "čl. 19",
    scope := fun s => s.forum = .fbihCourt ∧ s.phase ≠ .none ∧ s.offence ≠ .traffic ∧ right s.stage ∧
      s.otherGround = false ∧ ¬ begun s,
    exceptions := [{ source := zkpSrc "čl. 19", holds := fun s => s.zkpSaysOtherwise = true }],
    deontic := .duty fun _ c => c.adverse = false }

/-- The claim's reading: the approval to acquire (due under the law to whoever meets the conditions, "izdat će"), the
approval held and the weapon held are rights in the sense of čl. 19. -/
def zkpNorm : Norm Case Conduct := zkp19 fun _ => True

/-- Witness: a citizen in Zeničko-dobojski kanton owns a hunting rifle with a weapon certificate and is charged with an
offence outside traffic safety that carries up to three years (for example čl. 53 of the weapons law itself).
The indictment is confirmed and there is no judgment yet. Criminal proceedings run against the person, so čl. 37 st. 1 orders the rifle taken away.
The criminal procedure law governs the same case: the proceedings run before a municipal court of the Federation, the
offence carries at most five years, and there is no convicting judgment, so no limitation may begin. -/
def witness : Case :=
  { inCanton := true, personCovered := true, serviceWeapon := false, categoryB := true, stage := .weaponHeld,
    offence := .other, penalty := .prison 3, phase := .indictmentConfirmed, forum := .fbihCourt,
    otherGround := false, zkpSaysOtherwise := false, partsOnly := false }

theorem weapons_applies : weaponsNorm.applies witness := by
  refine ⟨?_, ?_⟩
  · simp [weaponsNorm, conditionFails, witness]
  · intro e he
    simp [weaponsNorm] at he
    rcases he with he | he <;> subst he <;> simp [witness]

/-- The criminal procedure rule governs the witness on every reading that takes what the person holds there as a right. -/
theorem zkp_applies {right : Stage → Prop} (h : right .weaponHeld) : (zkp19 right).applies witness := by
  refine ⟨?_, ?_⟩
  · simp [zkp19, begun, upToFive, witness, h]
  · intro e he
    simp [zkp19] at he
    subst he
    simp [witness]

theorem clash (right : Stage → Prop) (s : Case) : Deontic.Clash weaponsNorm.deontic (zkp19 right).deontic s := by
  intro c h
  have h₁ : c.adverse = true := h.1
  have h₂ : c.adverse = false := h.2
  rw [h₁] at h₂
  cases h₂

/-- Nothing settles the pair: the laws belong to two legal orders (canton and Federation) and neither yields to the
other, so *specialis* and *posterior* do not apply. -/
theorem unsettled (right : Stage → Prop) :
    ¬ Settled weaponsNorm (zkp19 right) ∧ ¬ Settled (zkp19 right) weaponsNorm :=
  unsettled_of_order_ne (by simp [weaponsNorm, zkp19, cantonSrc, zkpSrc]) (fun h => h) (fun h => h)

/-- The conflict: the weapons law orders the measure now, the criminal procedure law forbids it until a
convicting judgment. -/
theorem conflict : GenuineConflict weaponsNorm zkpNorm :=
  ⟨witness, ⟨weapons_applies, zkp_applies trivial, clash _ witness⟩, unsettled _⟩

/-- The conflict needs no more than that keeping a registered weapon one owns is a right. -/
theorem conflict_weapon_held : GenuineConflict weaponsNorm (zkp19 fun t => t = .weaponHeld) :=
  ⟨witness, ⟨weapons_applies, zkp_applies rfl, clash _ witness⟩, unsettled _⟩

/-- **Added after the comparison** (MH-2520; the definitions above are unchanged): the witness's case at every stage the law
covers, so also for a person who only applies. For the applicant it needs the reading that a right still to be acquired is covered. -/
theorem conflict_every_stage (t : Stage) : GenuineConflictAt weaponsNorm zkpNorm { witness with stage := t } := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, clash _ _⟩, unsettled _⟩
  · simp [weaponsNorm, conditionFails, witness]
  · intro e he
    simp [weaponsNorm] at he
    rcases he with he | he <;> subst he <;> simp [witness]
  · simp [zkpNorm, zkp19, begun, upToFive, witness]
  · intro e he
    simp [zkpNorm, zkp19] at he
    subst he
    simp [witness]

/-! ## Controls -/

/-- If nothing the weapons law takes or refuses is a right in the sense of čl. 19, the norms never meet. -/
theorem no_collision_if_no_right (s : Case) : ¬ Collide weaponsNorm (zkp19 fun _ => False) s :=
  fun h => h.2.1.1.2.2.2.1

/-- Once a convicting judgment is given, čl. 19 forbids nothing. -/
theorem no_collision_after_conviction (s : Case) (h : s.phase = .convictedNotFinal ∨ s.phase = .convictedFinal) :
    ¬ Collide weaponsNorm zkpNorm s :=
  fun hc => hc.2.1.1.2.2.2.2.2 (h.elim Or.inl fun h => Or.inr (Or.inl h))

/-- For heavier offences the confirmed indictment is enough for both laws. -/
theorem no_collision_over_five (s : Case) (hp : s.phase = .indictmentConfirmed) (h : ¬ upToFive s.penalty) :
    ¬ Collide weaponsNorm zkpNorm s :=
  fun hc => hc.2.1.1.2.2.2.2.2 (Or.inr (Or.inr ⟨hp, h⟩))

end BihLaw.Findings.Bih3432CrossCheck
