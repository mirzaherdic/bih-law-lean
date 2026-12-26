import BihLaw.Findings.Bih1792

/-!
# BIH-2655: the mandate of a rector, vice-rector or college director convicted of a criminal offence ends on the day the judgment is final (ZDK Zakon o visokom obrazovanju čl. 62 st. 1 tač. e) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. a)

Formalized in MH-1933. The sanctions and the deletion of a conviction are those of BIH-1792 (`BihLaw/Findings/Bih1792.lean`); the shape (a duty against a
duty) is that of BIH-2216. This module also holds what BIH-2654 and BIH-2656 share: the office holder, the measure and the federal norm.

**The federal law** ("KZ"): Krivični zakon Federacije Bosne i Hercegovine, 36/03 with its amendments to 58/25 (applied in `corpus/`), in force 1. 8. 2003.
* čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana kazna, sudska opomena ili uvjetna osuda ili
  kad je učinitelj oslobođen kazne.' St. 3: 'Pravne posljedice osude mogu se propisati samo zakonom i nastupaju po sili zakona kojim su propisane.'
* čl. 118 st. 1: 'Pravne posljedice osude koje se odnose na prestanak ili gubitak određenih prava jesu: a) prestanak vršenja određenih poslova ili funkcija u
  organima vlasti, trgovačkim društvima ili u drugim pravnim osobama'.
* čl. 119 st. 1: 'Pravne posljedice osude nastupaju danom pravosnažnosti presude.'
* čl. 14 st. 2: the general part applies to children over 14 and younger adults 'osim ako posebnim zakonom nije drukčije propisano'.

**The cantonal law.** Zakon o visokom obrazovanju, Službene novine Zeničko-dobojskog kantona 12/22 with its amendments to 19/26.
* čl. 62 st. 1: 'Rektoru, prorektoru i direktoru visoke škole prestaje mandat: … c) prijevremenim razrješenjem; … e) danom pravosnažnosti sudske presude kojom
  je osuđen za krivično djelo.' Tač. e was added by 5/25 čl. 9 st. 1. Until then the conviction was a ground of st. 2 ('Senat donosi odluku o razrješenju …
  a) ako bude pravosnažno osuđen za krivično djelo'), which the same article (st. 2) deleted: the canton took the case from the senate and gave it to the law.
* čl. 17 st. 3: 'Visokoškolska ustanova ima status pravnog lica.'

**The common questions, judged for this provision.**
1. *A legal consequence? Yes*, in its plainest form: the function in a legal person ends (KZ čl. 118 st. 1 tač. a), by force of the law and on the very day
   čl. 119 st. 1 names. Nobody weighs repute or fitness. If it were none, čl. 117 st. 2 would not speak to it (`no_conflict_if_not_consequence`).
2. *Deletion*: the case arises on the day the judgment is final, when no conviction is deleted; the condition is written all the same, in favour of no conflict.
3. *Cantonal laws*: as in BIH-1792; on the other reading nothing collides (`no_conflict_if_not_addressed`).

Modelling choices.
* Conduct: whether the institution treats the mandate as ended because of the conviction (`onConviction`) or on another ground (`onOtherGround`: a dismissal
  under st. 2, a security measure). KZ forbids only the first.
* 'osuđen' covers a fine, a suspended sentence, a remitted punishment and prison; a court admonition is left out (`Convicted`), in favour of no conflict.
* The conviction becomes final during the mandate ('prestaje mandat').
* The dean is not covered: čl. 71 st. 7 leaves the decision to the council.
* After prison KZ allows the measure and nothing collides (`no_collision_after_prison`).
* `enacted` of the cantonal norm is the day 5/25 entered into force, 15. 4. 2025 (`norms.jsonl`; added in the cross-check MH-2304); across two legal orders no
  rule uses it.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih2655

open BihLaw Bih1792

/-- The functions in an institution of higher education that the three findings concern. -/
inductive Office where
  /-- 'rektor' of a university. -/
  | rector
  /-- 'prorektor' of a university. -/
  | viceRector
  /-- 'direktor visoke škole'. -/
  | collegeDirector
  /-- 'dekan' of a unit of a university. -/
  | dean
  /-- 'direktor instituta' as a member of a university. -/
  | instituteDirector
  deriving Repr, DecidableEq

/-- A person convicted by a final judgment under the criminal law of the Federation. -/
structure OfficeHolder where
  office : Office
  /-- The judgment became final while the mandate was running. -/
  finalDuringMandate : Bool
  /-- The conviction: the sanction and what decides on its deletion (KZ čl. 125). The fields of `Case` about a post sought play no part. -/
  conviction : Case
  /-- A child over 14 or a younger adult for whom a special law provides otherwise (KZ čl. 14 st. 2). -/
  specialLawForYoung : Bool
  /-- A reasoned proposal for dismissal on this ground is before the deciding body, and any consent the law asks for is given. No part of čl. 62 st. 1 tač. e;
  used by BIH-2654 and BIH-2656. -/
  proposalBeforeBody : Bool
  deriving Repr

/-- What happens to the mandate. -/
structure Measure where
  /-- Ended because of the conviction. -/
  onConviction : Bool
  /-- Ended on another ground. -/
  onOtherGround : Bool
  deriving Repr, DecidableEq

/-- KZ čl. 14 st. 2: 'osim ako posebnim zakonom nije drukčije propisano'. -/
def young : Exception OfficeHolder :=
  { source := federalSource "čl. 14 st. 2", holds := fun h => h.specialLawForYoung = true }

/-- KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a (quoted above), under a reading of the common questions. Conditions: a fine, a court admonition, a suspended
sentence or a remitted punishment; a function in a legal person (every `Office` is one) held when the judgment became final. Exception: čl. 14 st. 2.
Compliant: the function is not ended because of the conviction. -/
def federalUnder (r : Reading) : Norm OfficeHolder Measure :=
  { source := federalSource "čl. 117 st. 2"
    enacted := 20030801
    scope := fun h => r.addressesCantons = true ∧ r.isConsequence = true ∧ h.conviction.sanction.NoConsequence ∧ h.finalDuringMandate = true
    exceptions := [young]
    deontic := .duty fun _ m => m.onConviction = false }

def federal : Norm OfficeHolder Measure := federalUnder taken

/-- 'Rektoru, prorektoru i direktoru visoke škole'. -/
def Covered (o : Office) : Prop := o = .rector ∨ o = .viceRector ∨ o = .collegeDirector

/-- ZDK čl. 62 st. 1 tač. e (quoted above). Conditions: rector, vice-rector or college director; convicted of a criminal offence by a judgment that became
final during the mandate; the conviction not deleted. Compliant: the mandate is treated as ended because of the conviction. -/
def cantonal : Norm OfficeHolder Measure :=
  { source := { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o visokom obrazovanju",
                gazette := "Službene novine Zeničko-dobojskog kantona 12/22, 15/24 – autentično tumačenje, 5/25, 12/26, 19/26",
                article := "čl. 62 st. 1 tač. e" }
    enacted := 20250415
    scope := fun h => Covered h.office ∧ Convicted h.conviction.sanction ∧ h.finalDuringMandate = true ∧ ¬ h.conviction.Deleted
    deontic := .duty fun _ m => m.onConviction = true }

/-- The federal norm governs every adult office holder with one of the sanctions of čl. 117 st. 2. -/
theorem federal_applies {h : OfficeHolder} (hs : h.conviction.sanction.NoConsequence) (hm : h.finalDuringMandate = true)
    (hy : h.specialLawForYoung = false) : federal.applies h := by
  refine ⟨⟨rfl, rfl, hs, hm⟩, ?_⟩
  intro e he
  simp only [federal, federalUnder, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h' => Bool.false_ne_true (hy.symm.trans h')

/-- No measure both ends the mandate because of the conviction and does not. -/
theorem no_measure (m : Measure) : ¬ (m.onConviction = false ∧ m.onConviction = true) :=
  fun ⟨h1, h2⟩ => Bool.false_ne_true (h1.symm.trans h2)

/-- Every covered office holder fined, given a suspended sentence or freed from punishment during the mandate is a case of the conflict. -/
theorem genuineAt (h : OfficeHolder) (ho : Covered h.office) (hs : h.conviction.sanction.NoConsequence) (hc : Convicted h.conviction.sanction)
    (hm : h.finalDuringMandate = true) (hd : ¬ h.conviction.Deleted) (hy : h.specialLawForYoung = false) :
    GenuineConflictAt federal cantonal h :=
  ⟨⟨federal_applies hs hm hy, Norm.applies_of_no_exceptions rfl ⟨ho, hc, hm, hd⟩, no_measure⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ .canton "Zeničko-dobojski"; exact Jurisdiction.noConfusion) id id⟩

/-- An adult office holder on the day the judgment becomes final: nothing paid or served yet, no period of deletion running. -/
def onFinality (o : Office) (s : Sanction) : OfficeHolder :=
  { office := o, finalDuringMandate := true, specialLawForYoung := false, proposalBeforeBody := true
    conviction := { post := .rectorOrDirector, sanction := s, monthsSince := none, deletionBlocked := false, deletedByCourt := false,
                    consequenceEndedByCourt := false, securityMeasure := false, eligible := true } }

theorem onFinality_not_deleted (o : Office) (s : Sanction) : ¬ (onFinality o s).conviction.Deleted :=
  fun ⟨_, _, ht, _⟩ => Option.noConfusion ht

/-- The witness in words: a rector is fined for theft (KZ čl. 286 st. 1: 'novčanom kaznom ili kaznom zatvora do tri godine') and the judgment becomes final
during the mandate. Čl. 62 st. 1 tač. e ends the mandate that day because of the conviction; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a lets no such
consequence follow a fine. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨onFinality .rector .fine, genuineAt _ (Or.inl rfl) trivial (by simp [onFinality, Convicted]) rfl (onFinality_not_deleted _ _) rfl⟩

/-- The same after a suspended sentence for theft (open under KZ čl. 62 st. 3: 'kazna zatvora do dvije godine ili novčana kazna'). -/
theorem conflict_suspended : GenuineConflictAt federal cantonal (onFinality .rector .suspended) :=
  genuineAt _ (Or.inl rfl) trivial (by simp [onFinality, Convicted]) rfl (onFinality_not_deleted _ _) rfl

/-- The same for a vice-rector and for a college director. -/
theorem conflict_other_offices : GenuineConflictAt federal cantonal (onFinality .viceRector .fine) ∧
    GenuineConflictAt federal cantonal (onFinality .collegeDirector .fine) :=
  ⟨genuineAt _ (Or.inr (Or.inl rfl)) trivial (by simp [onFinality, Convicted]) rfl (onFinality_not_deleted _ _) rfl,
   genuineAt _ (Or.inr (Or.inr rfl)) trivial (by simp [onFinality, Convicted]) rfl (onFinality_not_deleted _ _) rfl⟩

/-- After prison KZ čl. 117 st. 2 does not speak, so nothing collides with it, whatever the cantonal norm. -/
theorem no_collision_after_prison {h : OfficeHolder} (n : Norm OfficeHolder Measure) (hp : h.conviction.sanction.IsPrison) :
    ¬ Collide federal n h := by
  rintro ⟨hf, _⟩
  have h1 : h.conviction.sanction.NoConsequence := hf.1.2.2.1
  cases hs : h.conviction.sanction <;> simp_all [Sanction.NoConsequence, Sanction.IsPrison]

/-- If the end of the mandate were no legal consequence of the conviction, nothing would collide. -/
theorem no_conflict_if_not_consequence (b : Bool) (n : Norm OfficeHolder Measure) : ¬ GenuineConflict (federalUnder ⟨false, b⟩) n :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.2.1

/-- If the general part did not address cantonal laws, nothing would collide. -/
theorem no_conflict_if_not_addressed (b : Bool) (n : Norm OfficeHolder Measure) : ¬ GenuineConflict (federalUnder ⟨b, false⟩) n :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1

end BihLaw.Findings.Bih2655
