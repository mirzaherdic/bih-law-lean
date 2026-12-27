import BihLaw.Findings.Bih3495

/-!
# BIH-3499: a person convicted of trafficking in adults is excluded from a post in an RS secondary school by the admission rulebook (čl. 5 st. 1 tač. 4) vs legal consequences of a conviction only by law (RS Krivični zakonik čl. 86 st. 3, 89 st. 4), and the school law does not list the offence (Zakon o srednjem obrazovanju i vaspitanju čl. 102 st. 4, 104 st. 1)

Formalized in MH-2472, with the shared model of `BihLaw/Findings/Bih3495.lean` (Krivični zakonik, KZ, quoted there, with what is outside the situation type).

**The rulebook.** Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем, Službeni glasnik Republike Srpske 24/19 (22. 3. 2019; in force 30. 3. 2019), made by the minister
under čl. 108 st. 5 of the school law; not amended.
* čl. 5 st. 1: 'Општи услови које кандидат треба да испуњава приликом пријављивања на јавни конкурс су: … 4) да није осуђиван правоснажном пресудом за кривична дјела учињена против достојанства личности, морала, службене
  дужности, трговине људима, злостављања дјетета, полног и другог насиља над дјететом или малољетним лицем, злоупотребе опојних средстава, …'. čl. 7 st. 2: the committee checks these conditions.

**The school law.** Zakon o srednjem obrazovanju i vaspitanju, Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26.
* čl. 102 st. 4: 'Rad u školi ne može obavljati lice koje je pravosnažnom presudom osuđivano ili ako je protiv njega pokrenut krivični postupak za krivična djela učinjena protiv službene dužnosti, protiv polnog
  integriteta, seksualnog zlostavljanja i iskorištavanja djeteta, falsifikovanje javne isprave, nedozvoljena proizvodnja i promet opojnih droga, omogućavanje uživanja opojnih droga, niti lice koje se vodi u Registru lica
  pravosnažno osuđenih za krivična djela seksualne zloupotrebe i iskorištavanja djece.'
* čl. 104 st. 1: 'Poslove nastavnika može da obavlja lice koje, osim opštih uslova utvrđenih opštim propisom o radu, ispunjava i sljedeće posebne uslove: …' (degree, medical certificate, professional examination).
* čl. 108 st. 3: the head employs the first candidate on the list. St. 5, 6: the minister's rulebook on the procedure and on scoring, with four criteria, none about convictions.
Trafficking in people is KZ čl. 145, in GLAVA XIII (freedoms and rights of citizens): on the rulebook's list by name, on the law's list neither by name nor by chapter.

**Readings.**
* The law's list is closed: 'ne može obavljati lice …' sets a bar, and čl. 108 st. 5 gives the minister procedure and scoring (as certified in BIH-0318 for pending proceedings).
* The rulebook's bar is a legal consequence of the conviction by content (KZ čl. 87 st. 2 tač. 1), and čl. 86 st. 3 leaves such bars to laws. As a mere condition of the post it would still have no place after prison
  (`conflict_on_either_reading`), and it would still go beyond the school law (`conflict_school_law`).
* The labour law lets an employer's own act add conditions (Zakon o radu čl. 26). That is part of `eligible`, met in the witness; the rulebook is the minister's act, not the employer's.
* Offences the rulebook names in words no chapter of KZ has ('против достојанства личности, морала') are left outside its list, which can only remove collisions.

**Priority.** A bylaw against laws of its own order: the laws are higher and nothing in the rulebook or the laws yields, so the conflict is genuine (`unsettled_of_rank_ne`), though the rulebook is later and special.
-/

namespace BihLaw.Findings.Bih3499

open BihLaw Bih3495

/-- The offences of the school law, čl. 102 st. 4. -/
def InLawList : Offence → Prop
  | .officialDuty | .sexualIntegrity | .sexualAbuseOfChild | .forgeryOfPublicDocument | .drugs => True
  | _ => False

/-- The offences of the rulebook, čl. 5 st. 1 tač. 4, as far as they are placed. -/
def InRulebookList : Offence → Prop
  | .officialDuty | .traffickingAdult | .sexualAbuseOfChild | .childAbuse | .drugs => True
  | _ => False

/-- For a school post a law lays down a bar only for the offences of čl. 102 st. 4; other rights are not at issue here. -/
def lawBarsPost (p : Person) : Prop := InLawList p.offence

/-- Rulebook čl. 5 st. 1 tač. 4 (quoted above), whatever the sanction; 'осуђиван' ends with the deletion. In force 30. 3. 2019. -/
def rulebook : Norm Person Decision :=
  bar { jurisdiction := .rs, rank := .bylaw, act := "Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем",
        gazette := "Službeni glasnik Republike Srpske 24/19", article := "čl. 5 st. 1 tač. 4" }
    20190330 .secondarySchoolPost fun o _ => InRulebookList o

def schoolSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju", gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

/-- Čl. 102 st. 4 (quoted above): a conviction, not deleted, for an offence of the list. -/
def schoolBar : Exception Person :=
  { source := schoolSource "čl. 102 st. 4", holds := fun p => InLawList p.offence ∧ ¬ p.Deleted }

/-- A sentence of prison not yet served keeps a person from work whatever the school law says; taken as an exception so that no such case is claimed. -/
def inPrison : Exception Person := notYetServed

/-- School law čl. 104 st. 1 (quoted above). Conditions: a school post, its other conditions met. Exceptions: čl. 102 st. 4, prison not yet served. Allowed: employing the person. -/
def schoolLaw : Norm Person Decision :=
  { source := schoolSource "čl. 104 st. 1, čl. 102 st. 4"
    scope := fun p => p.eligible = true ∧ p.right = .secondarySchoolPost
    exceptions := [schoolBar, inPrison]
    deontic := .permission fun _ d => d = .accept }

/-- Sentenced to four years for trafficking in adults, served a year ago: within the five years in which a law could lay down a bar. -/
def trafficker : Person :=
  { served .secondarySchoolPost .traffickingAdult with sanction := .prison 48, monthsSince := some 12 }

theorem trafficker_not_deleted : ¬ trafficker.Deleted := by
  rintro (h | ⟨_, t, ht, h⟩)
  · exact Bool.noConfusion h
  simp only [trafficker, Option.some.injEq] at ht
  subst ht
  rcases h with ⟨q, hq, hle⟩ | ⟨m, hm, hlt, hle, _⟩
  · simp [trafficker, deletionPeriod] at hq
    omega
  · omega

theorem rulebook_applies : rulebook.applies trafficker :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, trivial, trafficker_not_deleted⟩

theorem collide (c : Bool) : Collide (kz c lawBarsPost) rulebook trafficker :=
  ⟨kz_applies ⟨rfl, Or.inr trivial⟩ (fun h => Option.noConfusion h.2.1) Bool.false_ne_true (fun h => h.2.1), rulebook_applies, .accept, rfl, fun h => Decision.noConfusion h⟩

/-- The witness in words: a teacher over twenty-one recruited adults by deception to exploit their labour (KZ čl. 145 st. 1, from three years), was sentenced to four years of prison and served them a year ago, with no
other conviction and no security measure. They apply for a vacant teacher's post and meet every other condition. No law lays down a bar from the post for that offence, and a legal consequence can be laid down only by a law
(KZ čl. 86 st. 3), so čl. 89 st. 4 gives them every right; the rulebook excludes them. -/
theorem conflict : GenuineConflict (kz true lawBarsPost) rulebook :=
  ⟨trafficker, collide true, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same person under the school law: čl. 104 st. 1 lets them do a teacher's work, čl. 102 st. 4 does not list the offence. -/
theorem conflict_school_law : GenuineConflict schoolLaw rulebook := by
  refine ⟨trafficker, ⟨⟨⟨rfl, rfl⟩, ?_⟩, rulebook_applies, .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e he
  simp only [schoolLaw, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact fun h => h.1
  · exact fun h => Option.noConfusion h.2.1

/-- The laws are the higher norms and prevail. -/
theorem code_prevails : Prevails (kz true lawBarsPost) rulebook trafficker := by
  refine ⟨(collide true).1, rulebook_applies, ⟨.superior, Or.inl ⟨rfl, by show (0 : Nat) < 1; decide⟩, fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Rank.noConfusion h.2.1
  | posterior => exact Rank.noConfusion h.2.1
  | superior =>
    obtain ⟨⟨_, h⟩ | ⟨_, h, _⟩ | h, _⟩ := h
    · exact absurd h (by show ¬ (1 : Nat) < 0; decide)
    · exact Rank.noConfusion h
    · exact h
  | express => exact h.elim id fun h => h.1

/-- The collision stays if the condition were no legal consequence of the conviction. -/
theorem conflict_on_either_reading (c : Bool) : ∃ p, Collide (kz c lawBarsPost) rulebook p := ⟨_, collide c⟩

/-- Control: for an offence on both lists, against official duty, the school law bars the person too; within five years after prison nothing collides. -/
theorem no_collision_both_lists :
    ¬ Collide (kz true lawBarsPost) rulebook { trafficker with offence := .officialDuty } ∧ ¬ Collide schoolLaw rulebook { trafficker with offence := .officialDuty } := by
  constructor
  · exact fun ⟨hf, hb, _⟩ => hf.2 (byConsequence true lawBarsPost) (by simp [kz])
      ⟨rfl, trivial, trivial, fun t ht => by cases ht; decide, hb.1.2.2.2, rfl⟩
  · exact fun ⟨hf, hb, _⟩ => hf.2 schoolBar (by simp [schoolLaw]) ⟨trivial, hb.1.2.2.2⟩

/-- The other way to read čl. 102 st. 4, added at the cross-check (MH-2555): 'za krivična djela …' qualifies only the pending proceedings and any conviction bars. A law would then bar the witness too, and
nothing would collide. Not taken: the text of 41/18 read 'osuđivano za krivična djela učinjena protiv …', and 55/23 čl. 26 put 'ili ako je protiv njega pokrenut krivični postupak' between the verb and the list. -/
theorem no_collision_if_any_conviction_bars :
    ¬ Collide (kz true laidDown) rulebook trafficker ∧
      ¬ Collide { schoolLaw with exceptions := [{ source := schoolSource "čl. 102 st. 4", holds := fun p => ¬ p.Deleted }] } rulebook trafficker :=
  ⟨no_collision_within_five_years trivial (fun t ht => by cases ht; decide) rfl,
    not_collide_of_defeated_left ⟨_, List.mem_cons_self .., trafficker_not_deleted⟩⟩

end BihLaw.Findings.Bih3499
