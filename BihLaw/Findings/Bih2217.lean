import BihLaw.Findings.Bih2184

/-!
# BIH-2217: a person convicted of a listed offence may not be a member of the Concession Commission of the Federation, without a limit of time (Zakon o koncesijama čl. 10 st. 4) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1603, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: Krivični zakon, KZ, čl. 117–121 and 125, quoted there, the situation type,
the questions whether such a bar is a legal consequence of the conviction and whether it ends with the deletion).

**The concessions law.** Zakon o koncesijama, Službene novine Federacije BiH 40/02 (21. 8. 2002), in force on the eighth day after publication (čl. 41), 29. 8. 2002;
61/06, in force 17. 10. 2006.
* čl. 10 st. 4: 'Lice koje je pravosnažno osuđeno zbog krivičnog djela protiv imovine, privrede, ustavnog poretka, zloupotrebe službenog ili druge odgovorne dužnosti
  ne može biti imenovano za člana Komisije.' Not amended by 61/06.
* čl. 9 st. 3, 4 (added by 61/06): for a concession with a municipality's consent two more members come from the municipal council's list, 'i na njih se primjenjuju
  ograničenja predviđena u članu 10. st. 4., 5. i 7'.
* čl. 7 st. 1: the Commission is an independent regulatory body; membership is a function in a body of authority (KZ čl. 118 st. 2 tač. a).

**Priority.** One legal order, one rank, two acts, and no clause of either on the other (KZ čl. 419 repeals only the former Krivični zakon).
* *Lex specialis* points to čl. 10 st. 4: one post and a list of offences, against every right and every offence in KZ.
* *Lex posterior* points to KZ, in force 1. 8. 2003. (58/25 reworded čl. 121 st. 1; the limits in čl. 117 and 119 stand since 2003.)
* So neither is settled (`unsettled_specialis_posterior`). If a later general law is taken to leave an earlier special one untouched, the bar stands and the pair is
  settled for it. Against that, KZ čl. 119 st. 2 speaks of exactly such bars laid down by other laws and leaves them only a shorter time.
* **The two members from a municipal list are not claimed.** Čl. 9 st. 4 was written in 2006, so there the bar is both special and later: `settled_local_members`.

**KZ as one rule.** What a conviction may close is one rule in KZ, written in several articles: nothing after a fine, a suspended sentence, an admonition or a remitted
punishment (čl. 117 st. 2); after prison no more than a legal consequence, for at most ten years, and a security measure (čl. 121 st. 1, čl. 119 st. 2). It is encoded as
one norm (`federal`), whose conditions hold for every person ever convicted and every right. Taken apart into the two halves of BIH-1792, neither half would cover all
convictions of čl. 10 st. 4, so *lex specialis* as `MoreSpecific` defines it would point nowhere, and the later KZ would prevail (`settled_if_taken_apart`). That is an
effect of cutting the rule in two, not a reading of the law: the text of čl. 10 st. 4 is the special one on either count.

**The witnesses.** After prison: grave theft in a group, KZ čl. 287 st. 4, 'od jedne do osam godina', so six years can be imposed. After a fine: theft, čl. 286 st. 1,
'novčanom kaznom ili kaznom zatvora do tri godine'. The case after prison stands also if the bar were a mere condition of the post, since čl. 121 st. 1 knows no third kind
of limit; the case after a fine rests on the bar being a legal consequence. `eligible` (the other conditions of the post) stands in both norms alike.
-/

namespace BihLaw.Findings.Bih2217

open BihLaw Bih1792 Bih2184

/-- A convicted person who seeks a post or another right. -/
structure Person where
  person : Case
  /-- The offence is one against property, the economy or the constitutional order, or the abuse of an official or other responsible post (čl. 10 st. 4). -/
  listed : Bool
  deriving Repr

/-- 'Poslije izdržane, oproštene ili zastarjele kazne' (čl. 121 st. 1): before that a sentence of prison still stands in the way. -/
def notYetServed : Exception Person :=
  { source := federalSource "čl. 121 st. 1", holds := fun p => p.person.sanction.IsPrison ∧ p.person.monthsSince = none }

/-- KZ čl. 121 st. 1 with čl. 117 st. 2 and čl. 119 st. 2 (quoted in `Bih1792.lean`). Conditions: a convicted person who meets the other conditions of the right.
Exceptions: prison not yet served, remitted or time-barred; a security measure; a legal consequence that may still run (only after prison, at most ten years, not after
deletion). Allowed: admitting the person. -/
def federal : Norm Person Decision :=
  { source := federalSource "čl. 121 st. 1, čl. 119 st. 2, čl. 117 st. 2"
    enacted := 20030801
    scope := fun p => p.person.eligible = true
    exceptions := [notYetServed,
      { source := bySecurityMeasure.source, holds := fun p => bySecurityMeasure.holds p.person },
      { source := (byConsequence taken).source, holds := fun p => (byConsequence taken).holds p.person }]
    deontic := .permission fun _ d => d = .accept }

/-- The shape of the bar of čl. 10 st. 4. Conditions: the post; a conviction (a court admonition is left out) for a listed offence, not deleted; the other conditions of
the post met. Compliant: not appointing the person. -/
def commissionBar (article : String) (inForce : Nat) (post : Post) : Norm Person Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o koncesijama", gazette := "Službene novine Federacije BiH 40/02, 61/06", article := article }
    enacted := inForce
    scope := fun p => p.person.eligible = true ∧ p.person.post = post ∧ Convicted p.person.sanction ∧ ¬ p.person.Deleted ∧ p.listed = true
    deontic := .duty fun _ d => d = .shutOut }

/-- Čl. 10 st. 4 (quoted above), for the permanent members. In force 29. 8. 2002. -/
def cl10 : Norm Person Decision := commissionBar "čl. 10 st. 4" 20020829 .concessionCommission

/-- Čl. 9 st. 4 with čl. 10 st. 4 (quoted above), for the members from a municipal list. In force 17. 10. 2006. -/
def cl9 : Norm Person Decision := commissionBar "čl. 9 st. 4, čl. 10 st. 4" 20061017 .concessionLocalMember

/-- The bar for one post is strictly narrower than the general rule: a founder of a bank falls only under the latter. -/
theorem bar_moreSpecific (article : String) (inForce : Nat) (post : Post) (h : post ≠ .bankFounder) :
    PrevailsBy .specialis (commissionBar article inForce post) federal :=
  ⟨rfl, rfl, fun _ hp => hp.1, ⟨⟨afterFine .bankFounder, true⟩, rfl, fun hp => h hp.2.1.symm⟩⟩

theorem acts_ne : federal.source.act ≠ "Zakon o koncesijama" := by
  show "Krivični zakon Federacije Bosne i Hercegovine" ≠ "Zakon o koncesijama"
  decide

/-- KZ is the later of the two for the permanent members. -/
theorem federal_later : PrevailsBy .posterior federal cl10 :=
  ⟨rfl, rfl, acts_ne, by decide, by decide⟩

theorem unsettled : ¬ Settled federal cl10 ∧ ¬ Settled cl10 federal :=
  (unsettled_specialis_posterior (bar_moreSpecific _ _ _ (by decide)) federal_later).symm

/-- Six years of prison for grave theft in a group, served eleven years ago. -/
def witnessPrison : Person := ⟨afterPrison .concessionCommission, true⟩

/-- A fine for theft, paid a year ago. -/
def witnessFine : Person := ⟨afterFine .concessionCommission, true⟩

/-- The witness in words: an economist sentenced to six years of prison for grave theft served the sentence eleven years ago, has no later conviction and is proposed as a
member of the Commission. The conviction is deleted only after 15 years, so čl. 10 st. 4 bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago
and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict_after_prison : GenuineConflictAt federal cl10 witnessPrison := by
  refine ⟨⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl
    ⟨rfl, rfl, by simp [Convicted, witnessPrison, afterPrison], afterPrison_not_deleted _, rfl⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩, unsettled⟩
  intro e he
  simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact fun h => Option.noConfusion h.2
  · exact Bool.false_ne_true
  · intro h
    have := h.2.2.1 132 rfl
    omega

/-- The commoner case: an economist fined for theft paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflictAt federal cl10 witnessFine := by
  refine ⟨⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl
    ⟨rfl, rfl, by simp [Convicted, witnessFine, afterFine], afterFine_not_deleted _, rfl⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩, unsettled⟩
  intro e he
  simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact fun h => h.1
  · exact Bool.false_ne_true
  · exact fun h => h.2.1

/-- Čl. 10 st. 4 is in genuine conflict with the Krivični zakon (witness: `conflict_after_prison`). -/
theorem conflict : GenuineConflict federal cl10 :=
  ⟨witnessPrison, conflict_after_prison⟩

/-! ## Where nothing collides, and what is settled -/

/-- Within ten years after prison KZ allows the bar, unless a court ended it. -/
theorem no_collision_within_ten_years {p : Person} (hp : p.person.sanction.IsPrison) (ht : ∀ t, p.person.monthsSince = some t → t ≤ 120)
    (hcourt : p.person.consequenceEndedByCourt = false) : ¬ Collide federal cl10 p :=
  fun ⟨hf, hb, _⟩ => hf.2 { source := (byConsequence taken).source, holds := fun p => (byConsequence taken).holds p.person }
    (by simp [federal]) ⟨rfl, hp, ht, hb.1.2.2.2.1, hcourt⟩

/-- A norm of one legal order and rank does not prevail by *lex superior* over a federal one. -/
theorem not_superior {a b : Norm Person Decision} (ha : a.source.jurisdiction = .fbih) (hr : a.source.rank = b.source.rank)
    (ho : ¬ a.outranks b.source) : ¬ PrevailsBy .superior a b := by
  rintro ⟨⟨_, h⟩ | ⟨h, _⟩ | h, _⟩
  · exact Rank.above_ne h hr
  · rw [ha] at h
    exact Jurisdiction.noConfusion h
  · exact ho h

/-- For the two members from a municipal list the bar is special and later, so it prevails: no defect. -/
theorem settled_local_members : Settled cl9 federal := by
  have hs := bar_moreSpecific "čl. 9 st. 4, čl. 10 st. 4" 20061017 .concessionLocalMember (by decide)
  refine ⟨⟨.specialis, rfl, hs⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact h.2.2.2.elim fun t ⟨hb, ha⟩ => ha (hs.2.2.1 t hb)
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior => exact not_superior rfl rfl id h
  | express => exact h.elim id fun h => h.1

/-- If the federal rule were cut in two and only the half on prison (čl. 121 st. 1) set against čl. 10 st. 4, neither would be the narrower one and the later KZ would
prevail. -/
theorem settled_if_taken_apart : Settled (pullback Person.person rehabilitation) cl10 := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, acts_ne, by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis =>
    exact (h.2.2.1 witnessFine ⟨rfl, rfl, by simp [Convicted, witnessFine, afterFine], afterFine_not_deleted _, rfl⟩).2.1
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior => exact not_superior rfl rfl id h
  | express => exact h.elim id fun h => h.1

end BihLaw.Findings.Bih2217
