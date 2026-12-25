import BihLaw.Defeasible

/-!
# BIH-1792, blind cross-check (MH-1593)

Independent second formalization, from the claim and the corpus text only. The law of Kanton Sarajevo on student organisation
keeps anyone once convicted from being president of the students' union or of a students' parliament, with no end in time.
The Krivični zakon FBiH applies its general part to the offenders of all offences laid down by laws in the Federation (čl. 14
st. 1), cantonal ones included (čl. 2 st. 1), lets legal consequences of a conviction follow only an actual prison sentence
(čl. 117 st. 2), and ends a ban on acquiring rights ten years after the punishment at the latest (čl. 119 st. 2).

Not modelled, because each only widens the permission: a shorter statutory duration (čl. 119 st. 2 in fine), a court's order
ending the consequence after three years (čl. 120 st. 2), amnesty and pardon (čl. 122, 123).
-/

namespace BihLaw.Findings.Bih1792CrossCheck

/-- The functions the cantonal bar covers. -/
inductive Office where
  /-- 'Predsjednik Unije' (čl. 21) -/
  | unionPresident
  /-- 'Predsjednik SPVU-e' (čl. 31) -/
  | parliamentPresident
  deriving DecidableEq

/-- What the person was found guilty of: the cantonal article names all three. -/
inductive Delict where
  /-- 'krivično djelo' -/
  | krivicnoDjelo
  /-- 'privredni prestup' -/
  | privredniPrestup
  /-- 'prekršaj' -/
  | prekrsaj
  deriving DecidableEq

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

/-- One person with one judgment of guilt, who seeks the function. -/
structure Situation where
  office : Office
  delict : Delict
  /-- the student organisation is a legal person (čl. 8 st. 4: by entry in the registers) -/
  legalPerson : Bool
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
  | takesFunction
  | keptOut
  deriving DecidableEq

/-- KZ FBiH čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena
novčana kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen kazne.' -/
def Outcome.NoLegalConsequence : Outcome → Prop
  | .prison => False
  | _ => True

/-- KZ FBiH čl. 121 st. 1 with čl. 119 st. 2: the prison sentence was served, remitted or barred by limitation, and
the longest time a ban on acquiring rights can last ('najduže deset godina od dana izdržane, oproštene ili zastarjele
kazne') is over. -/
def BanExpired (s : Situation) : Prop :=
  s.outcome = .prison ∧ s.punishmentOver = true ∧ 10 * 12 < s.monthsSince

/-- KZ FBiH čl. 121 st. 1: 'Poslije izdržane, oproštene ili zastarjele kazne zatvora ili kazne dugotrajnog zatvora, osuđene
osobe uživaju sva prava utvrđena ustavom, zakonom i drugim propisima i mogu sticati sva prava, osim onih koja su im ograničena
sigurnosnom mjerom ili nastupanjem pravne posljedice osude.' A legal consequence that is a ban on acquiring rights, such as
'zabrana vršenja određenih poslova ili funkcija u organima vlasti, trgovačkim društvima ili u drugim pravnim osobama' (čl. 118
st. 2 tač. a), lasts 'najduže deset godina' (čl. 119 st. 2) and cannot follow a fine, a court admonition, a suspended sentence
or a release from punishment (čl. 117 st. 2). So the conviction alone no longer keeps the person out: they may take the
function if they meet its other conditions and no security measure restricts them. The student organisation must be a
'pravna osoba' for tač. a to name the function (čl. 8 st. 4 of the cantonal law), and only a 'krivično djelo' is governed.
Exception: čl. 14 st. 2, 'osim ako posebnim zakonom nije drukčije propisano' (children over 14 and younger adults). -/
def federal : Norm Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Krivični zakon Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
      article := "čl. 121 st. 1, čl. 119 st. 2, čl. 117 st. 2, čl. 118 st. 2 tač. a" }
  enacted := 20030801
  scope s :=
    s.delict = .krivicnoDjelo ∧ s.legalPerson = true ∧ s.final = true ∧ s.fbihOffence = true ∧
      s.securityMeasure = false ∧ s.otherConditionsMet = true ∧ (s.outcome.NoLegalConsequence ∨ BanExpired s)
  exceptions :=
    [{ source :=
          { jurisdiction := .fbih, rank := .law
            act := "Krivični zakon Federacije Bosne i Hercegovine"
            gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
            article := "čl. 14 st. 2" }
       holds := fun s => s.specialLawForYoung = true }]
  deontic := .permission fun _ c => c = .takesFunction

/-- Čl. 21 st. 3: 'Predsjednik Unije ne može biti lice osuđivano za krivično djelo, privredni prestup ili prekršaj.' Čl. 31 st. 3
says the same of 'Predsjednik SPVU-e'. Any final conviction, whatever the sanction and however long ago; both functions and all
three kinds of offence are cases of the situation type, so finality is the only condition left.

The exception is the federal rule on deletion, KZ FBiH čl. 125 st. 7: 'Brisanjem osude iz kaznene evidencije … počinitelj
krivičnog djela smatra se neosuđivanim': a person whose conviction is deleted is not caught. -/
def cantonal : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "Sarajevo", rank := .law
      act := "Zakon o studentskom organizovanju na području Kantona Sarajevo"
      gazette := "Službene novine Kantona Sarajevo 11/10"
      article := "čl. 21 st. 3, čl. 31 st. 3" }
  enacted := 20100515
  scope s := s.final = true
  exceptions :=
    [{ source :=
          { jurisdiction := .fbih, rank := .law
            act := "Krivični zakon Federacije Bosne i Hercegovine"
            gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
            article := "čl. 125 st. 7" }
       holds := fun s => s.delict = .krivicnoDjelo ∧ s.deleted = true }]
  deontic := .duty fun _ c => c ≠ .takesFunction

/-- Different legal orders and no clause of either act giving way: no reconciling rule orders the two. -/
theorem unsettled : ¬ Settled federal cantonal ∧ ¬ Settled cantonal federal :=
  unsettled_of_order_ne (by simp [federal, cantonal]) (fun h => h) (fun h => h)

/-- Six years of prison served eleven years ago; no deletion yet, because čl. 125 st. 1 tač. f asks for 15 years. -/
def afterPrison (o : Office) : Situation :=
  { office := o, delict := .krivicnoDjelo, legalPerson := true, final := true, outcome := .prison,
    fbihOffence := true, specialLawForYoung := false, punishmentOver := true, monthsSince := 132,
    securityMeasure := false, deleted := false, otherConditionsMet := true }

/-- The time limit: in every function the bar still holds after the ten years. -/
theorem genuine_after_prison (o : Office) : GenuineConflictAt federal cantonal (afterPrison o) := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .takesFunction, rfl, fun h => h rfl⟩, unsettled⟩
  · cases o <;> simp [federal, BanExpired, Outcome.NoLegalConsequence, afterPrison]
  · cases o <;> simp [federal, BanExpired, Outcome.NoLegalConsequence, afterPrison]
  · cases o <;> simp [cantonal, afterPrison]
  · cases o <;> simp [cantonal, afterPrison]

/-- A fine paid a year ago; no deletion yet, because čl. 125 st. 1 tač. c asks for three years. -/
def fined (o : Office) : Situation :=
  { office := o, delict := .krivicnoDjelo, legalPerson := true, final := true, outcome := .fine,
    fbihOffence := true, specialLawForYoung := false, punishmentOver := true, monthsSince := 12,
    securityMeasure := false, deleted := false, otherConditionsMet := true }

/-- The fine: no legal consequence can follow it, yet the cantonal bar applies for every function. -/
theorem genuine_after_fine (o : Office) : GenuineConflictAt federal cantonal (fined o) := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .takesFunction, rfl, fun h => h rfl⟩, unsettled⟩
  · cases o <;> simp [federal, BanExpired, Outcome.NoLegalConsequence, fined]
  · cases o <;> simp [federal, BanExpired, Outcome.NoLegalConsequence, fined]
  · cases o <;> simp [cantonal, fined]
  · cases o <;> simp [cantonal, fined]

/-- A member of the union's assembly stands for president of the union. The sentence was six years of prison, served eleven years ago, so the conviction is not
deleted (čl. 125 st. 1 tač. f: 15 years), no legal consequence can last any longer, and the federal law lets the person acquire
the right; the cantonal law still keeps them out. The same person fined a year ago is `genuine_after_fine`. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨afterPrison .unionPresident, genuine_after_prison _⟩

/-- Control: once the conviction is deleted the two norms never collide. -/
theorem no_conflict_when_deleted (s : Situation) (hk : s.delict = .krivicnoDjelo) (h : s.deleted = true) :
    ¬ GenuineConflictAt federal cantonal s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.mpr rfl, ⟨hk, h⟩⟩)

/-- Control: a prison sentence that is not yet over, or over for at most ten years, gives no collision; the canton may
bar the person then (čl. 119 st. 2). -/
theorem no_conflict_within_ten_years (s : Situation) (hp : s.outcome = .prison)
    (h : s.punishmentOver = false ∨ s.monthsSince ≤ 120) : ¬ GenuineConflictAt federal cantonal s := by
  intro hg
  have hs := hg.1.1.1
  simp only [federal, hp, Outcome.NoLegalConsequence, BanExpired, false_or, true_and] at hs
  rcases h with h | h
  · simp [h] at hs
  · omega

end BihLaw.Findings.Bih1792CrossCheck
