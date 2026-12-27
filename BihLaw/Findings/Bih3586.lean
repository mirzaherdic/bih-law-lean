import BihLaw.Findings.Bih3584

/-!
# BIH-3586: a former member of the Presidency, chair of the Council of Ministers or foreign minister once punished for an offence gets no diplomatic passport, without a limit of time and by a rulebook (Pravilnik o izdavanju diplomatskih pasoša čl. 4 st. 2) vs consequences of a conviction only by law, at most ten years, never after a fine (state Krivični zakon čl. 113 st. 2, 3, 115 st. 2, 117 st. 1)

Formalized in MH-2454, with the shared model of BIH-3584 (`BihLaw/Findings/Bih3584.lean`: Krivični zakon, KZ, čl. 113–117 and 121, quoted there).

**The rulebook.** Pravilnik o izdavanju diplomatskih pasoša, Službeni glasnik BiH 95/14 (9. 12. 2014), in force on the eighth day (čl. 11 st. 3), 17. 12. 2014, with 28/18 and 36/20.
* čl. 4 st. 2: 'Diplomatski pasoš neće se izdati bivšem funkcioneru sa liste A iz tačke 29., 30. i 31., ukoliko je krivično kažnjavan ili se protiv njega vodi krivični postupak, ili ukoliko se radi o
  funkcioneru koji je smijenjen.' The list repeats it, 'neće moći ostvariti pravo na diplomatski pasoš ukoliko su krivično kažnjavani …', and adds a term not completed.
* Lista A: 29. 'Bivši članovi Predsjedništva BiH', 30. 'Bivši predsjedavajući Vijeća ministara BiH', 31. 'Bivši ministri vanjskih poslova BiH'; these persons 'ostvaruju pravo na diplomatski pasoš po osnovu
  ranije obavljane funkcije'. So the rulebook itself calls it a right, and čl. 3 st. 1 tač. a orders the issue ('izdaje se').
* The law it carries out, Zakon o putnim ispravama Bosne i Hercegovine, gives citizens the right to a travel document 'pod uslovima propisanim ovim zakonom' (čl. 3 st. 1), counts the diplomatic passport among
  them (čl. 4 st. 1), and lists the grounds of refusal in čl. 21 without a past conviction.

**Readings.**
* The refusal is a legal consequence of the conviction: 'zabrana sticanja dozvola ili odobrenja koja se izdaju odlukom organa vlasti ili statusa koji se priznaje odlukom organa vlasti' (KZ čl. 114 st. 2 tač. c).
  If the passport were a mere courtesy outside that list, the case after a fine would fall (`Bih3584.no_collision_after_fine_if_not_consequence`); the case after prison would stand, as čl. 117 st. 1 covers
  all rights 'utvrđena … drugim propisima' (`collide_on_either_reading`).
* 'Krivično kažnjavan': a fine and prison are punishments; a suspended sentence and a remitted punishment are left out, in favour of no conflict. So is the time after the deletion.
* `eligible`: no pending proceedings, no removal from office, the term completed, no ground of čl. 21.
* A bylaw cannot lay a legal consequence down (KZ čl. 113 st. 3), so the exception of čl. 117 st. 1 never holds for this bar (`kz` with `byLaw := false`), and the bar collides also within the ten years
  (`conflict_within_ten_years`).

**Priority.** A law against a bylaw of one legal order: the law is to be applied (`superior`), which does not cure the rulebook.
-/

namespace BihLaw.Findings.Bih3586

open BihLaw Bih3584

/-- 'Krivično kažnjavan': a punishment was imposed. -/
def Punished : Sanction → Prop
  | .prison _ | .longTermPrison | .fine => True
  | _ => False

/-- Čl. 4 st. 2 (quoted above). Conditions: a former holder of one of the three offices who applies for the passport; punished for an offence; not deleted; no other ground of refusal. Compliant: refusing. -/
def cl4 : Norm Person Decision :=
  bar { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o izdavanju diplomatskih pasoša", gazette := "Službeni glasnik BiH 95/14, 28/18, 36/20", article := "čl. 4 st. 2" }
    20141217 .formerOfficialsPassport Punished

theorem unsettled (c : Bool) : ¬ Settled (kz c false) cl4 ∧ ¬ Settled cl4 (kz c false) :=
  unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id

/-- The witness in words: a former foreign minister fined for an offence paid the fine a year ago and asks for the diplomatic passport of former ministers. Čl. 4 st. 2 has the Ministry refuse it to anyone
punished; KZ čl. 113 st. 2 lets no legal consequence follow a fine, and st. 3 none be laid down by a rulebook. -/
theorem conflict : GenuineConflict (kz true false) cl4 :=
  ⟨fined .formerOfficialsPassport, collide_after_fine false _ _ _ _ trivial, unsettled true⟩

/-- After six years of prison served eleven years ago: also over the ten years of čl. 115 st. 2. -/
theorem conflict_after_prison : GenuineConflictAt (kz true false) cl4 (served .formerOfficialsPassport 72 132) :=
  ⟨collide_after_prison true false _ _ _ _ trivial, unsettled true⟩

/-- Two years after a sentence of four years was served the conviction stands: čl. 121 st. 1 tač. e asks for ten. -/
theorem recent_not_deleted : ¬ (served .formerOfficialsPassport 48 24).Deleted := by
  rintro ⟨_, t, ht, h⟩
  simp only [served, Option.some.injEq] at ht
  subst ht
  rcases h with ⟨q, hq, hle⟩ | ⟨m, hm, hlt, hle, _⟩
  · simp [served, deletionPeriod] at hq
    omega
  · omega

/-- Within the ten years a law could close the right, a rulebook cannot (čl. 113 st. 3). -/
theorem conflict_within_ten_years : GenuineConflictAt (kz true false) cl4 (served .formerOfficialsPassport 48 24) := by
  refine ⟨⟨⟨⟨rfl, Or.inl rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, trivial, recent_not_deleted⟩, .accept, rfl, fun h => Decision.noConfusion h⟩, unsettled true⟩
  intro e he
  simp only [kz, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact fun h => Option.noConfusion h.2
  · exact Bool.false_ne_true
  · exact fun h => Bool.noConfusion h.2.1

/-- The law is the norm to apply. -/
theorem law_prevails : PrevailsBy .superior (kz true false) cl4 :=
  ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-- The case after prison collides also if the refusal were no legal consequence. -/
theorem collide_on_either_reading (c : Bool) : Collide (kz c false) cl4 (served .formerOfficialsPassport 72 132) :=
  collide_after_prison c false _ _ _ _ trivial

/-- If the refusal were no legal consequence, nothing would collide after a fine. -/
theorem no_collision_if_not_consequence : ¬ Collide (kz false false) cl4 (fined .formerOfficialsPassport) :=
  no_collision_after_fine_if_not_consequence false _ _

end BihLaw.Findings.Bih3586
