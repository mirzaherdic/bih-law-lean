import BihLaw.Defeasible

/-!
# BIH-1794, blind cross-check (MH-1593)

Independent second formalization, from the claim and the corpus text only. The law of Kanton 10 on police officers
bars an officer with any final conviction from promotion.
The Krivični zakon FBiH applies its general part to the offenders of all offences laid down by laws in the Federation (čl. 14
st. 1), cantonal ones included (čl. 2 st. 1), lets legal consequences of a conviction follow only an actual prison sentence
(čl. 117 st. 2). The claim is limited to that rule; a promotion after a prison sentence is outside it.

Not modelled, because each only widens the permission: the ends of a legal consequence after prison (čl. 119 st. 2, čl. 120
st. 2), amnesty and pardon (čl. 122, 123).
-/

namespace BihLaw.Findings.Bih1794CrossCheck

/-- What the judgment imposed (KZ FBiH čl. 41, 60–62, čl. 117 st. 2). -/
inductive Outcome where
  /-- 'kazna zatvora' or 'kazna dugotrajnog zatvora', not suspended -/
  | prison
  /-- 'novčana kazna' alone -/
  | fine
  /-- 'sudska opomena' -/
  | admonition
  /-- 'uvjetna osuda' -/
  | suspended
  /-- 'učinitelj oslobođen kazne' -/
  | released
  deriving DecidableEq

/-- One person with one judgment of guilt, who seeks the promotion. -/
structure Situation where
  /-- a police officer of the Police Administration of Kanton 10 (čl. 2) who applied for the advertised higher rank
  (čl. 86 st. 1 tač. a and b) -/
  officerApplied : Bool
  /-- the judgment is final ('pravosnažna') -/
  final : Bool
  outcome : Outcome
  /-- the offence is one 'propisan zakonima u Federaciji' (KZ FBiH čl. 14 st. 1) -/
  fbihOffence : Bool
  /-- the offender was a child or a younger adult for whom a special law provides otherwise (čl. 14 st. 2) -/
  specialLawForYoung : Bool
  /-- the punishment was served, remitted or barred by limitation -/
  punishmentOver : Bool
  /-- full months since that day -/
  monthsSince : Nat
  /-- a security measure restricts the right sought -/
  securityMeasure : Bool
  /-- the conviction was deleted from the criminal record (čl. 125) -/
  deleted : Bool
  /-- every other condition of the cantonal law is met -/
  otherConditionsMet : Bool

/-- What happens to the person. -/
inductive Conduct where
  | promoted
  | notPromoted
  deriving DecidableEq

/-- KZ FBiH čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena
novčana kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne.' -/
def Outcome.NoLegalConsequence : Outcome → Prop
  | .prison => False
  | _ => True

/-- KZ FBiH čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana
kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne.' One of those consequences is 'zabrana sticanja …
unapređenja u službi' (čl. 118 st. 2 tač. b). So such a conviction cannot keep the officer from promotion: they may be promoted
if they applied, meet every other condition and no security measure restricts them.
Exception: čl. 14 st. 2, 'osim ako posebnim zakonom nije drukčije propisano' (children over 14 and younger adults). -/
def federal : Norm Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Krivični zakon Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
      article := "čl. 117 st. 2, čl. 118 st. 2 tač. b" }
  enacted := 20030801
  scope s :=
    s.officerApplied = true ∧ s.final = true ∧ s.fbihOffence = true ∧ s.securityMeasure = false ∧
      s.otherConditionsMet = true ∧ s.outcome.NoLegalConsequence
  exceptions :=
    [{ source :=
          { jurisdiction := .fbih, rank := .law
            act := "Krivični zakon Federacije Bosne i Hercegovine"
            gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
            article := "čl. 14 st. 2" }
       holds := fun s => s.specialLawForYoung = true }]
  deontic := .permission fun _ c => c = .promoted

/-- Čl. 86 st. 1: 'Policijski službenik može biti promaknut u viši čin kada se ispune svi sljedeći uvjeti: … c) da policijski
službenik ima preporuku povjerenstva'; st. 2: 'Prije davanja preporuke … povjerenstvo za promicanje utvrđuje da policijski
službenik ispunjava sve sljedeće kriterije: … h) da mu nije izrečena pravomoćna osuđujuća presuda za kazneno djelo.' Without the
criterion there is no recommendation and no promotion, whatever the sanction.

The exception is the federal rule on deletion, KZ FBiH čl. 125 st. 7: 'Brisanjem osude iz kaznene evidencije … počinitelj
krivičnog djela smatra se neosuđivanim': a person whose conviction is deleted is not caught. -/
def cantonal : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "10", rank := .law
      act := "Zakon o policijskim službenicima Kantona 10"
      gazette := "Narodne novine Hercegbosanske županije 11/23"
      article := "čl. 86 st. 2 tač. h" }
  enacted := 20231230
  scope s := s.officerApplied = true ∧ s.final = true
  exceptions :=
    [{ source :=
          { jurisdiction := .fbih, rank := .law
            act := "Krivični zakon Federacije Bosne i Hercegovine"
            gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
            article := "čl. 125 st. 7" }
       holds := fun s => s.deleted = true }]
  deontic := .duty fun _ c => c ≠ .promoted

/-- Different legal orders and no clause of either act giving way: no reconciling rule orders the two. -/
theorem unsettled : ¬ Settled federal cantonal ∧ ¬ Settled cantonal federal :=
  unsettled_of_order_ne (by simp [federal, cantonal]) (fun h => h) (fun h => h)

/-- A fine paid a year ago; no deletion yet, because čl. 125 st. 1 tač. c asks for three years. -/
def fined : Situation :=
  { officerApplied := true, final := true, outcome := .fine, fbihOffence := true, specialLawForYoung := false,
    punishmentOver := true, monthsSince := 12, securityMeasure := false, deleted := false,
    otherConditionsMet := true }

/-- The fine: no legal consequence can follow it, yet the cantonal bar applies. -/
theorem genuine_after_fine : GenuineConflictAt federal cantonal (fined) := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .promoted, rfl, fun h => h rfl⟩, unsettled⟩
  · simp [federal, Outcome.NoLegalConsequence, fined]
  · simp [federal, Outcome.NoLegalConsequence, fined]
  · simp [cantonal, fined]
  · simp [cantonal, fined]

/-- The suspended sentence, during the probation time: the same collision. -/
theorem genuine_after_suspended :
    GenuineConflictAt federal cantonal { fined with outcome := .suspended, punishmentOver := false, monthsSince := 0 } := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .promoted, rfl, fun h => h rfl⟩, unsettled⟩
  · simp [federal, Outcome.NoLegalConsequence, fined]
  · simp [federal, fined]
  · simp [cantonal, fined]
  · simp [cantonal, fined]

/-- An officer of the Police Administration of Kanton 10, fined for a criminal offence a year ago, applies for an advertised
higher rank and meets every other criterion. The conviction is final and not deleted (čl. 125 st. 1 tač. c: three years), so the
commission may not recommend them; the federal law says that no ban on promotion can follow a fine. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨fined, genuine_after_fine⟩

/-- Control: once the conviction is deleted the two norms never collide. -/
theorem no_conflict_when_deleted (s : Situation) (h : s.deleted = true) :
    ¬ GenuineConflictAt federal cantonal s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.mpr rfl, h⟩)

end BihLaw.Findings.Bih1794CrossCheck
