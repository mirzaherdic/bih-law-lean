import BihLaw.Findings.Bih2189

/-!
# BIH-2205: a person convicted of a listed offence may not be rector, dean, director or founder of an institution of higher education, without a limit of time (USK Zakon o visokom obrazovanju čl. 86 st. 5, čl. 88 st. 8, čl. 35 st. 6) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1600. The federal norms, the common questions and the readings not taken are in `BihLaw/Findings/Bih1792.lean`; the shape of a bar after
listed offences in `BihLaw/Findings/Bih2178.lean`; the founder's list in `BihLaw/Findings/Bih2189.lean`.

**The cantonal law.** Zakon o visokom obrazovanju na području Unsko-sanskog kantona, Službeni glasnik Unsko-sanskog kantona 26/24 (18. 9. 2024), in force on
the eighth day after publication, 26. 9. 2024 (čl. 145).
* čl. 86 st. 5: 'Rektor univerziteta, odnosno direktor visoke škole ne može biti lice koje je pravosnažnom presudom osuđeno za krivično djelo podmićivanja i
  krivično djelo protiv odgovorne i druge službene dužnosti, kao i za krivična djela protiv spolnog integriteta i krivična djela na štetu djece i
  maloljetnika.'
* čl. 88 st. 8: the same words for 'dekan, odnosno direktor instituta'.
* čl. 35 st. 6: 'Osnivač visokoškolske ustanove ne može biti fizičko lice koje je pravosnažnom presudom osuđeno na kaznu zatvora za krivična djela učinjena
  protiv službene dužnosti, protiv spolnog integriteta, seksualnog zlostavljanja i iskorištavanja djeteta, protiv života i tijela, protiv slobode i prava
  čovjeka i građanina, protiv braka, porodice i mladeži …'
* čl. 86 st. 1–3, čl. 88 st. 3, 4: rector, director and dean are chosen among teachers employed there, by the senate or the council of the unit; čl. 36 st. 1,
  4: the founder needs a consent. Nothing in the law keeps a convicted person from being such a teacher, so the witnesses can be eligible (`eligible`).
The first two bars close a function in a legal person (KZ čl. 118 st. 2 tač. a), the third an approval (tač. c).

**'za krivično djelo podmićivanja i krivično djelo protiv … dužnosti'** (`ListReading`). Taken: a list of kinds, each enough alone (`anyKind`); nothing suggests
that a bribe alone should not count. On the strict reading (`both`) a conviction for bribery and for an offence against official duty together is asked for.
The conflict stands on both (`conflict_on_either_list_reading`, `conflict_suspended_on_either_list_reading`), with a person convicted of both.

**The sanctions.** Čl. 86 and 88 ask for a conviction of any kind; čl. 35 for a sentence of prison. The witnesses fit the KZ: taking a bribe, čl. 380 st. 1,
'kaznom zatvora od jedne do deset godina'; giving one, čl. 381 st. 1, 'od šest mjeseci do pet godina', and st. 2, 'novčanom kaznom ili kaznom zatvora do tri
godine'; abuse of office, čl. 383 st. 1, 'od šest mjeseci do pet godina'. A suspended sentence is open where at most two years are fixed (čl. 62 st. 3, 4).
-/

namespace BihLaw.Findings.Bih2205

open BihLaw Bih1792 Bih2178

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24", article := article }

/-- How 'krivično djelo podmićivanja i krivično djelo protiv odgovorne i druge službene dužnosti' is read. -/
inductive ListReading where
  | anyKind
  | both
  deriving Repr, DecidableEq

/-- An offence of this kind is among those of the conviction. -/
def Has (os : List Offence) (k : OffenceKind) : Prop := ∃ o ∈ os, o.kind = k

/-- The offences of čl. 86 st. 5 and čl. 88 st. 8. Of the offences 'na štetu djece i maloljetnika' only the sexual abuse of a child is modelled: the others
only add persons to the bar. -/
def ListedHead : ListReading → List Offence → Prop
  | .anyKind, os => Has os .bribery ∨ Has os .officialDuty ∨ Has os .sexual ∨ Has os .sexualAbuseOfChild
  | .both, os => (Has os .bribery ∧ Has os .officialDuty) ∨ Has os .sexual ∨ Has os .sexualAbuseOfChild

/-- USK čl. 86 st. 5 (quoted above). Conditions: rector of a university or director of a college; convicted, whatever the sanction; of listed offences. -/
def cl86 (r : ListReading) : Norm Conviction Decision :=
  listedBar (cantonalSource "čl. 86 st. 5") 20240926 [.rectorOrDirector] Convicted (ListedHead r)

/-- USK čl. 88 st. 8 (quoted above). Conditions: dean or director of an institute; the rest as in čl. 86. -/
def cl88 (r : ListReading) : Norm Conviction Decision :=
  listedBar (cantonalSource "čl. 88 st. 8") 20240926 [.deanOrInstituteDirector] Convicted (ListedHead r)

/-- USK čl. 35 st. 6 (quoted above). Conditions: founder of an institution of higher education, a natural person; sentenced to prison; for a listed
offence. -/
def cl35 : Norm Conviction Decision :=
  listedBar (cantonalSource "čl. 35 st. 6") 20240926 [.founder] Sanction.IsPrison Bih2189.ListedFounder

/-- KZ čl. 380 st. 1, up to ten years. -/
def takingBribe : Offence := ⟨.bribery, 120⟩

/-- KZ čl. 381 st. 1, up to five years. -/
def givingBribe : Offence := ⟨.bribery, 60⟩

/-- KZ čl. 381 st. 2, a fine or up to three years. -/
def givingBribeForLawfulAct : Offence := ⟨.bribery, 36⟩

/-- KZ čl. 383 st. 1, up to five years. -/
def abuseOfOffice : Offence := ⟨.officialDuty, 60⟩

/-- A suspended sentence whose probation still runs. -/
def onProbation (p : Post) : Case :=
  { post := p, sanction := .suspended, monthsSince := none, deletionBlocked := false, deletedByCourt := false,
    consequenceEndedByCourt := false, securityMeasure := false, eligible := true }

theorem onProbation_not_deleted (p : Post) : ¬ (onProbation p).Deleted := fun ⟨_, _, ht, _⟩ => Option.noConfusion ht

theorem listed_both (r : ListReading) (o : Offence) (ho : o.kind = .bribery) : ListedHead r [o, abuseOfOffice] := by
  cases r
  · exact Or.inl ⟨o, by simp, ho⟩
  · exact Or.inl ⟨⟨o, by simp, ho⟩, ⟨abuseOfOffice, by simp, rfl⟩⟩

/-! ## After prison -/

/-- The witness in words: a professor sentenced to six years of prison for taking a bribe served the sentence eleven years ago, has no later conviction,
teaches again and stands for rector. The conviction is deleted only after 15 years, so čl. 86 st. 5 bars them; under KZ čl. 119 st. 2 every ban from the
conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onConviction rehabilitation) (cl86 .anyKind) :=
  listed_after_prison true "Unsko-sanski" rfl .rectorOrDirector (by decide) (by simp [Convicted]) [takingBribe] (Or.inl ⟨takingBribe, by simp, rfl⟩)

/-- The same for a dean. -/
theorem conflict_dean : GenuineConflict (onConviction rehabilitation) (cl88 .anyKind) :=
  listed_after_prison true "Unsko-sanski" rfl .deanOrInstituteDirector (by decide) (by simp [Convicted]) [takingBribe]
    (Or.inl ⟨takingBribe, by simp, rfl⟩)

/-- The same for a founder, sentenced for grave bodily injury (KZ čl. 172 st. 2). -/
theorem conflict_founder : GenuineConflict (onConviction rehabilitation) cl35 :=
  listed_after_prison true "Unsko-sanski" rfl .founder (by decide) trivial _ Bih2189.graveInjury_listed_founder

/-- On either reading of 'i', and whether or not the bar is a legal consequence: a person sentenced to six years for taking a bribe and abuse of office. -/
theorem conflict_on_either_list_reading (r : ListReading) (isConsequence : Bool) :
    GenuineConflict (onConviction (rehabilitationUnder ⟨isConsequence, true⟩)) (cl86 r) ∧
      GenuineConflict (onConviction (rehabilitationUnder ⟨isConsequence, true⟩)) (cl88 r) :=
  ⟨listed_after_prison isConsequence "Unsko-sanski" rfl .rectorOrDirector (by decide) (by simp [Convicted]) _ (listed_both r takingBribe rfl),
    listed_after_prison isConsequence "Unsko-sanski" rfl .deanOrInstituteDirector (by decide) (by simp [Convicted]) _ (listed_both r takingBribe rfl)⟩

/-! ## After a fine or a suspended sentence -/

/-- The commoner case: a professor fined for giving a bribe (KZ čl. 381 st. 2) paid the fine a year ago and stands for rector. KZ čl. 117 st. 2 lets no legal
consequence follow a fine; čl. 86 st. 5 bars them. -/
theorem conflict_after_fine : GenuineConflict (onConviction noConsequence) (cl86 .anyKind) :=
  listed_without_prison "Unsko-sanski" rfl (afterFine .rectorOrDirector) (by simp [afterFine]) trivial (by simp [Convicted, afterFine])
    (afterFine_not_deleted _) rfl rfl [givingBribeForLawfulAct] (Or.inl ⟨givingBribeForLawfulAct, by simp, rfl⟩)

/-- The same for a dean. -/
theorem conflict_dean_after_fine : GenuineConflict (onConviction noConsequence) (cl88 .anyKind) :=
  listed_without_prison "Unsko-sanski" rfl (afterFine .deanOrInstituteDirector) (by simp [afterFine]) trivial (by simp [Convicted, afterFine])
    (afterFine_not_deleted _) rfl rfl [givingBribeForLawfulAct] (Or.inl ⟨givingBribeForLawfulAct, by simp, rfl⟩)

/-- On either reading of 'i': a person given a suspended sentence for giving a bribe and abuse of office, still on probation. -/
theorem conflict_suspended_on_either_list_reading (r : ListReading) :
    GenuineConflict (onConviction noConsequence) (cl86 r) ∧ GenuineConflict (onConviction noConsequence) (cl88 r) :=
  ⟨listed_without_prison "Unsko-sanski" rfl (onProbation .rectorOrDirector) (by simp [onProbation]) trivial (by simp [Convicted, onProbation])
      (onProbation_not_deleted _) rfl rfl _ (listed_both r givingBribe rfl),
    listed_without_prison "Unsko-sanski" rfl (onProbation .deanOrInstituteDirector) (by simp [onProbation]) trivial (by simp [Convicted, onProbation])
      (onProbation_not_deleted _) rfl rfl _ (listed_both r givingBribe rfl)⟩

/-- The founder's bar asks for prison and collides in no case with KZ čl. 117 st. 2. -/
theorem founder_no_conflict_without_prison : ¬ GenuineConflict (onConviction noConsequence) cl35 :=
  listed_no_conflict_without_prison fun _ h => h

end BihLaw.Findings.Bih2205
