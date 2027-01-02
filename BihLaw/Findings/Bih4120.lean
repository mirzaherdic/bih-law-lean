import BihLaw.Findings.Bih4119

/-!
# BIH-4120: a person fined or given a suspended sentence for an economic offence may not be in the management of a company in Brčko District for five years (Zakon o preduzećima čl. 187 st. 4 tač. 1) vs no legal consequence after a fine or a suspended sentence (Krivični zakon čl. 117 st. 2)

Formalized in MH-3657, with the shared model of BIH-4119 (`BihLaw/Findings/Bih4119.lean`: Krivični zakon, KZ, čl. 14, 117 to 121 and 125, quoted there).

**The law on companies.** Zakon o preduzećima Brčko distrikta Bosne i Hercegovine (11/01); text 49/11 with 11/20.
* čl. 187 st. 4: 'Član uprave može biti svako poslovno sposobno fizičko lice, osim: 1. lica koje je tokom posljednjih pet (5) godina osuđivano za krivično djelo iz oblasti privrede, radnih odnosa, socijalne zaštite,
  upravljanja prirodnim bogatstvima, odnosno javnom ili privatnom imovinom ili lica koje je tokom posljednje dvije (2) godine izdržavalo zatvorsku kaznu za takvo krivično djelo ili 2. …'.
* čl. 204 st. 2 tač. 5: whoever cannot be in the management cannot be on the supervisory board; čl. 382 st. 6: nor the director of a limited company.
* čl. 433 st. 1 tač. 7: the company that forms its management against čl. 187 st. 4 is fined.
* *Date.* The paragraph stands in the same words in the text of 11/01 in the Assembly's register. 11/01 was adopted in July 2001 and is in force on
  the eighth day after publication (čl. 445 of that text). The day of publication was not found: 1. 9. 2001 stands here for it. `unsettled_any_date`: every day before 1. 7. 2003 gives the same result.

**Readings.**
* 'Osuđivano' covers every sentence: the second half sets a separate period for those who served prison.
* *Consequence or requirement.* KZ čl. 118 st. 2 tač. a names 'zabrana obavljanja određenih poslova ili funkcija u … privrednim društvima' as a legal consequence, and the bar asks for nothing but the conviction. If it is a
  requirement of the post and no consequence, čl. 117 st. 2 does not reach it and nothing collides (`no_conflict_if_not_consequence`): čl. 121 st. 1 does not help here, since it speaks only of prison.
* *What is compared.* As in BIH-4119: within the laws in the District the bar is the narrower rule (`conflict`); as written it also covers convictions under other codes and the later KZ prevails
  (`settled_if_compared_whole`). So too if čl. 117 st. 2 is taken alone, with the kind of sentence as its condition, since the bar also covers prison (`settled_if_taken_alone`).
* After prison nothing collides (`no_collision_after_prison`).

**Priority.** One legal order and rank, two acts, no clause of either on the other: *specialis* points to čl. 187 st. 4, *posterior* to KZ.
-/

namespace BihLaw.Findings.Bih4120

open BihLaw Bih4119

def companySource : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o preduzećima Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 49/11, 11/20", article := "čl. 187 st. 4 tač. 1" }

/-- The management, a director included, or (čl. 204 st. 2 tač. 5) the supervisory board. -/
def inCompany : Right → Prop := fun r => r = .management ∨ r = .supervisoryBoard

/-- The offences čl. 187 st. 4 tač. 1 names. -/
def economic : Offence → Prop := fun o => o = .economy ∨ o = .labour ∨ o = .socialProtection ∨ o = .naturalResources ∨ o = .property

/-- Convicted of such an offence in the last five years, or serving prison for one in the last two years. -/
def covers187 : Person → Prop := fun p =>
  economic p.offence ∧ (p.sinceJudgment ≤ 60 ∨ (p.sanction.IsPrison ∧ ∀ t, p.monthsSince = some t → t ≤ 24))

/-- Čl. 187 st. 4 tač. 1 (quoted above), compared within the laws in the District. -/
def cl187 (inForce : Nat := 20010901) : Norm Person Decision := bar companySource inForce inCompany covers187

/-- The same as written, whatever code the conviction is under. -/
def cl187Whole : Norm Person Decision := barWhole companySource 20010901 inCompany covers187

/-- Fined fourteen months ago, the fine paid a year ago. -/
def fined : Person :=
  { right := .management, offence := .economy, districtLaw := true, sanction := .fine, sinceJudgment := 14, monthsSince := some 12, onParole := false, deletionBlocked := false,
    deletedByCourt := false, deletedByPardon := false, consequenceEnded := false, securityMeasure := false, eligible := true }

/-- A suspended sentence half a year ago, the probation running. -/
def onProbation : Person := { fined with sanction := .suspended, sinceJudgment := 6, monthsSince := none }

/-- A year after the fine the conviction is not deleted: KZ čl. 125 st. 1 tač. c asks for three. -/
theorem fined_not_deleted : ¬ fined.Deleted := by
  rintro (h | ⟨_, t, ht, h⟩)
  · exact Bool.noConfusion h
  simp only [fined, Option.some.injEq] at ht
  subst ht
  rcases h with ⟨q, hq, hle⟩ | ⟨m, hm, _⟩
  · simp [fined, deletionPeriod] at hq
    omega
  · simp [fined] at hm

theorem onProbation_not_deleted : ¬ onProbation.Deleted := by
  rintro (h | ⟨_, _, h, _⟩)
  · exact Bool.noConfusion h
  · exact Option.noConfusion h

theorem fined_covered : covers187 fined := ⟨Or.inl rfl, Or.inl (by decide)⟩

theorem acts_ne : (kzSource "").act ≠ companySource.act := by
  show "Krivični zakon Brčko distrikta Bosne i Hercegovine" ≠ "Zakon o preduzećima Brčko distrikta Bosne i Hercegovine"
  decide

/-- On any day before KZ the bar is earlier and special: the two rules point opposite ways. -/
theorem unsettled_any_date {d : Nat} (h0 : 0 < d) (hd : d < 20030701) : ¬ Settled (kz true) (cl187 d) ∧ ¬ Settled (cl187 d) (kz true) :=
  (unsettled_specialis_posterior
    (a := cl187 d) (bar_specialis (src := companySource) (rights := inCompany) rfl rfl d covers187 (w := { fined with right := .other }) ⟨rfl, rfl⟩ fun h => h.elim (fun h => Right.noConfusion h) fun h => Right.noConfusion h)
    ⟨rfl, rfl, acts_ne, h0, hd⟩).symm

/-- The witness in words: a manager forged revenue stamps (KZ čl. 252 st. 1, a fine or prison up to three years, in the chapter on offences against the economy), was fined fourteen months ago and paid a year ago; there
is no other conviction. A company wants them as director. They were convicted within the last five years, so čl. 187 st. 4 tač. 1 forbids it; KZ čl. 117 st. 2 lets no legal consequence, a ban on functions in
companies included (čl. 118 st. 2 tač. a), follow a fine. -/
theorem conflict : GenuineConflict (kz true) cl187 :=
  ⟨fined, ⟨kz_applies ⟨rfl, rfl, Or.inl rfl⟩ (fun h => h.1) Bool.false_ne_true (fun h => h.2.1),
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, ⟨rfl, fined_covered⟩, fined_not_deleted⟩, .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_any_date (by decide) (by decide)⟩

/-- The same after a suspended sentence, while the probation runs. -/
theorem conflict_after_suspended : GenuineConflictAt (kz true) cl187 onProbation :=
  ⟨⟨kz_applies ⟨rfl, rfl, Or.inl rfl⟩ (fun h => h.1) Bool.false_ne_true (fun h => h.2.1),
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, ⟨rfl, Or.inl rfl, Or.inl (by decide)⟩, onProbation_not_deleted⟩, .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_any_date (by decide) (by decide)⟩

/-- After prison nothing collides: both periods of the bar are below the ten years of KZ čl. 119 st. 2. `ho`: a punishment ends after the judgment. -/
theorem no_collision_after_prison {p : Person} (hp : p.sanction.IsPrison) (ho : ∀ t, p.monthsSince = some t → t ≤ p.sinceJudgment) (hc : p.consequenceEnded = false) :
    ¬ Collide (kz true) cl187 p := by
  intro ⟨hf, hb, _⟩
  refine hf.2 (byConsequence true) (by simp [kz]) ⟨rfl, hp, ?_, hb.1.2.2.2, hc⟩
  intro t ht
  rcases hb.1.2.2.1.2.2 with h | ⟨_, h⟩
  · have := ho t ht
    omega
  · have := h t ht
    omega

/-! ## The other readings -/

/-- If the bar is a requirement of the post and no legal consequence, KZ does not reach it after any sanction but prison. -/
theorem no_conflict_if_not_consequence {p : Person} (hp : ¬ p.sanction.IsPrison) : ¬ Collide (kz false) cl187 p :=
  fun h => h.1.1.2.2.elim (fun h => Bool.noConfusion h) hp

/-- The bar as written also covers a person fined under an entity code, whom KZ čl. 14 st. 1 leaves out: the later KZ prevails. -/
theorem settled_if_compared_whole : Settled (kz true) cl187Whole :=
  settled_of_later rfl rfl rfl rfl acts_ne (by decide) (by decide)
    (not_moreSpecific_of (t := { fined with districtLaw := false }) ⟨rfl, Or.inl rfl, fined_covered, fined_not_deleted⟩ (fun h => Bool.noConfusion h.2.1)) id id id

/-- KZ čl. 117 st. 2 alone, the kind of sentence as its condition. -/
def kz117 : Norm Person Decision :=
  { kz true with
    source := kzSource "čl. 117 st. 2"
    scope := fun p => p.eligible = true ∧ p.districtLaw = true ∧ ¬ p.sanction.IsPrison
    exceptions := [bySecurityMeasure] }

/-- In prison for a year, convicted fourteen months ago. -/
def inPrison : Person := { fined with sanction := .prison 24, monthsSince := none }

theorem inPrison_not_deleted : ¬ inPrison.Deleted := by
  rintro (h | ⟨_, _, h, _⟩)
  · exact Bool.noConfusion h
  · exact Option.noConfusion h

/-- Against čl. 117 st. 2 alone the bar, which also covers prison, is not the narrower rule, and the later KZ prevails. -/
theorem settled_if_taken_alone : Settled kz117 cl187 :=
  settled_of_later rfl rfl rfl rfl acts_ne (by decide) (by decide)
    (not_moreSpecific_of (t := inPrison) ⟨rfl, Or.inl rfl, ⟨rfl, Or.inl rfl, Or.inl (by decide)⟩, inPrison_not_deleted⟩ (fun h => h.2.2 trivial)) id id id

end BihLaw.Findings.Bih4120
