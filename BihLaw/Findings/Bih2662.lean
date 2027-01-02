import BihLaw.Findings.Bih1792

/-!
# BIH-2662: the director of the police of Tuzlanski kanton fined for a criminal offence must be dismissed (Zakon o policijskim službenicima Tuzlanskog kantona čl. 68 tač. e) vs no legal consequence can follow a fine (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. a)

Formalized in MH-1935. This module also holds what BIH-2663 to BIH-2666 share: the situation type, the federal duty, the shape of the cantonal loss, the
general theorem and the readings not taken. Sanctions and the deletion of a conviction are those of BIH-1792 (`BihLaw/Findings/Bih1792.lean`).

**The federal law** ("KZ"): Krivični zakon Federacije Bosne i Hercegovine, 36/03 with its amendments to 58/25 (applied in `corpus/`; no official
consolidation), in force 1. 8. 2003.
* čl. 117 st. 1: 'Osude za određena krivična djela mogu imati za pravnu posljedicu prestanak ili gubitak određenih prava …' St. 2: 'Pravne posljedice osude
  ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne.'
  St. 3: 'Pravne posljedice osude mogu se propisati samo zakonom i nastupaju po sili zakona kojim su propisane.'
* čl. 118 st. 1: 'Pravne posljedice osude koje se odnose na prestanak ili gubitak određenih prava jesu: a) prestanak vršenja određenih poslova ili funkcija u
  organima vlasti, trgovačkim društvima ili u drugim pravnim osobama; b) prestanak zaposlenja ili prestanak vršenja određenog zvanja, poziva ili zanimanja;
  c) oduzimanje dozvola ili odobrenja koja se izdaju odlukom organa vlasti …'
* čl. 41: 'kazna' is prison, long-term prison or a fine ('c) novčana kazna'). Čl. 62 st. 1: in a suspended sentence the court 'utvrđuje kaznu'; it does not impose one.
* čl. 14 st. 2: for children over 14 and younger adults 'osim ako posebnim zakonom nije drukčije propisano'.

**The cantonal law.** Zakon o policijskim službenicima Tuzlanskog kantona, Službene novine Tuzlanskog kantona 7/22 (consolidated text, 21. 4. 2022), 17/23,
10/26. The first publication (6/06) was not read; `inForce` is the day the consolidated text appeared. No rule used here turns on it.
* čl. 68: 'Nadležni organ koji imenuje ravnatelja Uprave policije razriješit će ga sa dužnosti prije isteka mandata: … e) ukoliko je njemu izrečena
  pravomoćna kazna za kazneno djelo.' For an officer's employment čl. 120 st. 10 and čl. 130 st. 1 tač. i ask for 'kaznu zatvora'; čl. 68 does not.
* Zakon o unutarnjim poslovima Tuzlanskog kantona (4/10 to 14/18) čl. 46 st. 2 tač. b: a ground for dismissal is that 'su ispunjeni uvjeti za smjenu ili prestanak
  radnog odnosa, propisani Zakonom o policijskim službenicima'. Čl. 47: the independent board or the minister proposes, the other consents, the Government decides.

**The questions, decided for the group.**
1. *Is a measure that a body has to take a legal consequence that arises 'po sili zakona' (KZ čl. 117 st. 3)? Yes.* KZ names the consequences by content, and čl. 118
   st. 1 tač. a and b name these losses; the same list has the taking away of a licence (tač. c), which a body always has to carry out. The cantonal law ties the loss to
   the judgment and leaves nothing to weigh. If st. 3 were read as a definition, a law could escape st. 2 by ordering a body to do what the law may not do itself. This is an
   inference and no express clause; on the other reading nothing collides (`no_conflict_if_not_consequence`).
2. *Deletion*: the loss is modelled only while the conviction is not deleted (čl. 125 st. 7), in favour of no conflict.
3. *Cantonal laws*: as in BIH-1792, čl. 117 st. 3 addresses whatever law lays a consequence down. Otherwise nothing collides (`no_conflict_if_not_addressed`).

Modelling choices.
* 'izrečena pravomoćna kazna' covers prison and a fine only (`Punished`): no suspended sentence, court admonition or remitted punishment. The finding rests on the fine.
* `procedureOpen`: the body can take the decision (here: the proposal and the consent of čl. 47 are given). Čl. 47 st. 2 lets the Government consider the proposal; čl. 68 then
  says what it must decide.
* Conduct: whether the post is ended because of the conviction. Ending it on another ground (`onOtherGround`) breaks no KZ duty and is not at issue.
* Convictions under the codes of BiH, RS and Brčko are outside the situation type. After prison nothing collides (`no_collision_after_prison`).

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih2662

open BihLaw Bih1792

/-- The posts of BIH-2662 to 2666. -/
inductive Function where
  | policeDirector
  | policeBoardMember
  | policeOfficer
  /-- Teacher or professional associate of a primary school. -/
  | primaryTeacher
  /-- The same of a secondary school. -/
  | secondaryTeacher
  /-- Any other employee of a primary or secondary school. -/
  | otherSchoolEmployee
  /-- Head ('ravnatelj') of a centre for social care (BIH-4420). -/
  | socialCareCentreHead
  /-- Who provides social care independently, with an approval (BIH-4418). -/
  | independentSocialCare
  deriving Repr, DecidableEq

/-- The offences the provisions of the group name, and every other one. -/
inductive Offence where
  /-- KZ čl. 286. -/
  | theft
  /-- 'primanje dara i drugih oblika koristi' (KZ čl. 380). -/
  | receivingBribe
  /-- 'davanja dara i drugih oblika koristi' (KZ čl. 381). -/
  | givingBribe
  /-- 'primanje nagrade ili drugog oblika koristi za trgovinu utjecajem' (KZ čl. 382). -/
  | receivingForInfluence
  /-- 'davanje nagrade ili drugog oblika'. -/
  | givingForInfluence
  /-- 'protiv života i tijela' (KZ, chapter XVI). -/
  | lifeAndBody
  /-- Against the constitutional order. -/
  | constitutionalOrder
  /-- 'protiv spolne slobode i ćudoređa'. -/
  | sexualFreedom
  /-- 'protiv braka, obitelji i mladeži', apart from the next. -/
  | marriageAndFamily
  /-- 'zapuštanja i zlostavljanja djeteta ili maloljetne osobe' (KZ čl. 219, chapter XX, on marriage, family and youth). -/
  | childNeglectOrAbuse
  /-- 'neko drugo kazneno djelo protiv tjelesne zlouporabe djeteta ili maloljetne osobe'. -/
  | otherPhysicalAbuseOfChild
  /-- 'protiv slobode i prava čovjeka i građanina' (BIH-4418, 4420). -/
  | freedomsAndRights
  /-- 'protiv dostojanstva osobe i morala' (BIH-4418, 4420). -/
  | dignityAndMorals
  /-- 'protiv službene dužnosti i javnih ovlasti' (BIH-4420). -/
  | officialDuty
  /-- 'protiv Federacije BiH' (BIH-4420). -/
  | againstFederation
  /-- 'protiv imovine', apart from theft (BIH-4418). -/
  | otherProperty
  /-- 'protiv Županije' (BIH-4418). -/
  | againstCanton
  | other
  deriving Repr, DecidableEq

/-- A person convicted by a final judgment under the KZ. -/
structure Holder where
  function : Function
  /-- In that post now. -/
  inPost : Bool
  offence : Offence
  /-- The conviction: the sanction and what decides on its deletion (KZ čl. 125). The fields of `Case` about a post sought play no part. -/
  conviction : Case
  /-- The person was taken on although already convicted. -/
  convictedBeforeHire : Bool
  /-- The body that ends the post can take the decision: every step of the procedure before it is done and no time limit has run out. -/
  procedureOpen : Bool
  /-- A child over 14 or a younger adult for whom a special law provides otherwise (KZ čl. 14 st. 2). -/
  specialLawForYoung : Bool
  deriving Repr

/-- What the body does with the post. -/
structure Measure where
  /-- Ended because of the conviction. -/
  onConviction : Bool
  /-- Ended on another ground. -/
  onOtherGround : Bool
  deriving Repr, DecidableEq

/-! ## The federal duty -/

/-- KZ čl. 14 st. 2: 'osim ako posebnim zakonom nije drukčije propisano'. -/
def young : Exception Holder :=
  { source := federalSource "čl. 14 st. 2", holds := fun h => h.specialLawForYoung = true }

/-- KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a and b (quoted above), under a reading of the common questions. Conditions: a fine, a court admonition, a suspended
sentence or a remitted punishment; a post held. Exception: čl. 14 st. 2. Compliant: the post is not ended because of the conviction. -/
def federalUnder (r : Reading) : Norm Holder Measure :=
  { source := federalSource "čl. 117 st. 2"
    enacted := 20030801
    scope := fun h => r.addressesCantons = true ∧ r.isConsequence = true ∧ h.conviction.sanction.NoConsequence ∧ h.inPost = true
    exceptions := [young]
    deontic := .duty fun _ m => m.onConviction = false }

def federal : Norm Holder Measure := federalUnder taken

/-! ## The shape of the cantonal loss -/

/-- 'izrečena kazna' (KZ čl. 41): prison, long-term prison or a fine. -/
def Punished : Sanction → Prop
  | .prison _ | .longTermPrison | .fine => True
  | _ => False

/-- A loss after a conviction. Conditions: one of the posts `ps`, held now; a sanction the provision `covers`; `further`, what else it asks for; the conviction not
deleted (KZ čl. 125 st. 7). Compliant: the post is ended because of the conviction. -/
def loss (src : Source) (inForce : Nat) (ps : List Function) (covers : Sanction → Prop) (further : Holder → Prop) : Norm Holder Measure :=
  { source := src
    enacted := inForce
    scope := fun h => h.function ∈ ps ∧ h.inPost = true ∧ covers h.conviction.sanction ∧ further h ∧ ¬ h.conviction.Deleted
    deontic := .duty fun _ m => m.onConviction = true }

/-- Every person such a loss reaches after a sanction of KZ čl. 117 st. 2, and who is under no special law for the young, is a case of the conflict. -/
theorem genuineAt {src : Source} {inForce : Nat} {ps : List Function} {covers : Sanction → Prop} {further : Holder → Prop} (canton : String)
    (hj : src.jurisdiction = .canton canton) (h : Holder) (ha : (loss src inForce ps covers further).scope h)
    (hs : h.conviction.sanction.NoConsequence) (hy : h.specialLawForYoung = false) :
    GenuineConflictAt federal (loss src inForce ps covers further) h := by
  refine ⟨⟨⟨⟨rfl, rfl, hs, ha.2.1⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ha, ?_⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  · intro e he
    simp only [federal, federalUnder, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact fun h' => Bool.false_ne_true (hy.symm.trans h')
  · intro m hm
    have h1 : m.onConviction = false := hm.1
    have h2 : m.onConviction = true := hm.2
    exact Bool.false_ne_true (h1.symm.trans h2)

/-! ## Witnesses -/

/-- An adult in post whose judgment has just become final: the fine not yet paid, or the probation still running. -/
def justConvicted (f : Function) (o : Offence) (s : Sanction) (beforeHire : Bool := false) : Holder :=
  { function := f, inPost := true, offence := o, convictedBeforeHire := beforeHire, procedureOpen := true, specialLawForYoung := false
    conviction := { post := .licenceHeld, sanction := s, monthsSince := none, deletionBlocked := false, deletedByCourt := false,
                    consequenceEndedByCourt := false, securityMeasure := false, eligible := true } }

/-- No period for deletion has begun. -/
theorem justConvicted_not_deleted (f : Function) (o : Offence) (s : Sanction) (b : Bool) : ¬ (justConvicted f o s b).conviction.Deleted :=
  fun ⟨_, _, ht, _⟩ => Option.noConfusion ht

/-! ## Where nothing collides, and the readings not taken -/

/-- After prison KZ čl. 117 st. 2 does not speak, and no norm collides with it. -/
theorem no_collision_after_prison (n : Norm Holder Measure) {h : Holder} (hp : h.conviction.sanction.IsPrison) : ¬ Collide federal n h := by
  rintro ⟨hf, _⟩
  have h1 : h.conviction.sanction.NoConsequence := hf.1.2.2.1
  cases hs : h.conviction.sanction <;> simp_all [Sanction.NoConsequence, Sanction.IsPrison]

/-- If a measure a body has to take were no legal consequence of the conviction, nothing would collide. -/
theorem no_conflict_if_not_consequence (b : Bool) (n : Norm Holder Measure) : ¬ GenuineConflict (federalUnder ⟨false, b⟩) n :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.2.1

/-- If the general part did not address cantonal laws, nothing would collide. -/
theorem no_conflict_if_not_addressed (b : Bool) (n : Norm Holder Measure) : ¬ GenuineConflict (federalUnder ⟨b, false⟩) n :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1

/-! ## Tuzlanski kanton: the director of the police -/

/-- TK čl. 68 tač. e (quoted above). Conditions: director in office; a punishment imposed by a final judgment, a fine included; the proposal and consent of čl. 47 of
the internal affairs law given. Compliant: the director is dismissed because of it. -/
def cantonal : Norm Holder Measure :=
  loss
    { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o policijskim službenicima Tuzlanskog kantona",
      gazette := "Službene novine Tuzlanskog kantona 7/22 – prečišćeni tekst, 17/23, 10/26", article := "čl. 68 tač. e" }
    20220421 [.policeDirector] Punished (fun h => h.procedureOpen = true)

/-- The witness in words: the director of the police, an adult, is fined for theft (KZ čl. 286 st. 1: 'novčanom kaznom ili kaznom zatvora do tri godine'); the judgment is
final, the independent board proposes the dismissal and the minister consents. Čl. 68 tač. e orders the Government to dismiss; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a
lets no such consequence follow a fine. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨justConvicted .policeDirector .theft .fine,
    genuineAt "Tuzlanski" rfl _ ⟨by decide, rfl, trivial, rfl, justConvicted_not_deleted _ _ _ _⟩ trivial rfl⟩

/-- A suspended sentence imposes no punishment: tač. e does not reach it. -/
theorem suspended_not_covered {h : Holder} (hs : h.conviction.sanction = .suspended) : ¬ cantonal.applies h := by
  intro ha
  have h1 : Punished h.conviction.sanction := ha.1.2.2.1
  rw [hs] at h1
  exact h1

end BihLaw.Findings.Bih2662
