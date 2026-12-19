import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0575: a health worker on an especially hard job whose working time has expired and whose replacement has not come: may not leave the post (Županija Posavska, Zakon o zdravstvenoj zaštiti čl. 68 st. 7) vs may not work overtime on such jobs (Naputak 11/25 čl. 5 st. 2)

Županija Posavska: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26; 6/03 with the
three amending laws applied in `corpus/`, not an official consolidation). čl. 68 is original 2003 text; no amending law
changes st. 7. The minister's Naputak o radnom vremenu u zdravstvenim ustanovama Županije Posavske (Narodne novine
Županije Posavske 11/25; adopted 'Na temelju članka 68. stavak 9.' of the law; in force on adoption, 6.8.2025, čl. 17; no
amending act to 14/26). Both govern together since 6.8.2025. The Zakon o radu of the Federation (Službene novine
Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24) governs working time of every employment in the Federation (čl. 1).
Formalized in MH-628.

Law čl. 68 st. 7: 'Zdravstveni djelatnici ne mogu napustiti radno mjesto dok ne dobiju zamjenu, iako je njihovo radno
vrijeme proteklo, ako bi time bila dovedena u pitanje sigurnost pružanja zdravstvene zaštite građanima.' St. 8: leaving
is 'težu povredu radne obveze'. čl. 121 st. 1 tač. 7 fines the institution that 'dopusti da zdravstveni djelatnici
napuste radna mjesta dok ne dobiju zamjenu'.
Naputak čl. 5 st. 1: 'Pod poslovima i radnim zadacima sa posebno otežanim uvjetima rada smatraju se: − poslovi u
antituberkuloznom dispanzeru; − poslovi u mikrobiološkom laboratoriju; − poslovi u odjeljenju radiologije; − poslovi u
higijensko-epidemiološkoj službi.' St. 2: 'Djelatnik koji radi na poslovima iz stavka (1) ovog članka ne smije na takvim
poslovima raditi prekovremeno niti se smije na takvim poslovima uposliti kod drugog poslodavca.' čl. 6: 'Radno vrijeme
duže od punog radnog vremena može se uvesti u slučajevima: … − zamjene iznenada odsutnog radnika, …'. čl. 14 st. 1
repeats the law's duty for every worker of a public health institution ('ne može napustiti radno mjesto dok ne dobije
zamjenu, iako je njegovo radno vrijeme isteklo, ako bi time bilo dovedeno u pitanje osiguranje kontinuirane zdravstvene
zaštite').
Zakon o radu čl. 38 st. 1: '… radnik je, na zahtijev poslodavca, obavezan da radi duže od punog radnog vremena
(prekovremeni rad), a najviše do osam sati sedmično.'

Modelling choices.
* Situation: a health worker of a health institution of the Županija at the end of the shift that completes the
  worker's full working time; whether the job is one of Naputak čl. 5 st. 1; whether the replacement has come; and the
  law's condition that leaving would put at risk the safety of the care given to citizens, an `OpenTerm` (`safety`).
  Conduct: whether the worker stays on the post, working, after the working time has expired.
* Reading 1: 'ne mogu napustiti radno mjesto' is read as staying at work on the post, not mere presence.
* Reading 2 (quoted above): staying at work after the full working time has expired is 'prekovremeno' in the sense of
  Naputak čl. 5 st. 2: work 'duže od punog radnog vremena', which the Zakon o radu calls overtime ('(prekovremeni
  rad)', čl. 38 st. 1), and which the Naputak itself lists for 'zamjene iznenada odsutnog radnika' (čl. 6). The
  witness's shift completes the worker's full working time, so staying is beyond it.
* Naputak čl. 6 is not an exception to čl. 5 st. 2: čl. 5 st. 2 ('ne smije') is the rule for the hard jobs, and the
  Naputak names no exception to it. Not modelled as an exception.
* The law's norm is a duty to stay; Naputak čl. 5 st. 2 a duty not to stay. Cantonal bylaw against cantonal law, neither
  yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0575

/-- A health worker at the end of a shift. -/
structure Shift where
  /-- A health worker (zdravstveni djelatnik) employed in a health institution of the Županija (law čl. 68; Naputak
  čl. 1 st. 1). -/
  healthWorker : Bool
  /-- The worker's working time has expired, and with it the full working time (the shift completes it). -/
  workingTimeExpired : Bool
  /-- The replacement has come. -/
  replacementCame : Bool
  /-- The worker works on a job of Naputak čl. 5 st. 1 (e.g. 'poslovi u mikrobiološkom laboratoriju'). -/
  especiallyHardJob : Bool
  deriving Repr

/-- What the worker does once the working time has expired. -/
structure Conduct where
  /-- The worker stays on the post, working, after the (full) working time has expired. -/
  stays : Bool
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def naputakSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw,
    act := "Naputak o radnom vremenu u zdravstvenim ustanovama Županije Posavske",
    gazette := "Narodne novine Županije Posavske 11/25", article }

/-- Law čl. 68 st. 7: "ako bi time bila dovedena u pitanje sigurnost pružanja zdravstvene zaštite građanima". -/
def safety : OpenTerm Shift :=
  { term := "ako bi time bila dovedena u pitanje sigurnost pružanja zdravstvene zaštite građanima",
    source := lawSrc "čl. 68 st. 7",
    decidedBy := "the health institution (the head of the unit) when the shift ends; the employer in a disciplinary procedure for the serious breach of st. 8, under court review",
    why := "an assessment of the risk to the safety of care in the circumstances of the case; the law gives no criteria" }

/-- Law čl. 68 st. 7: "Zdravstveni djelatnici ne mogu napustiti radno mjesto dok ne dobiju zamjenu, iako je njihovo
radno vrijeme proteklo, ako bi time bila dovedena u pitanje sigurnost pružanja zdravstvene zaštite građanima."

Conditions encoded: a health worker; the working time has expired; the replacement has not come; leaving would put at
risk the safety of care (`safety`, open). No exception is written elsewhere. Compliant: the worker stays on the post. -/
def mayNotLeave : Norm Shift Conduct :=
  { source := lawSrc "čl. 68 st. 7"
    scope := fun s => s.healthWorker = true ∧ s.workingTimeExpired = true ∧ s.replacementCame = false ∧ safety.Holds s
    deontic := .duty fun _ c => c.stays = true }

/-- Naputak čl. 5 st. 2: "Djelatnik koji radi na poslovima iz stavka (1) ovog članka ne smije na takvim poslovima raditi
prekovremeno niti se smije na takvim poslovima uposliti kod drugog poslodavca."

Conditions encoded: a worker on a job of čl. 5 st. 1 whose full working time has expired (only then is staying
overtime, reading 2). No exception is written elsewhere. Compliant: the worker does not stay on the post working. -/
def noOvertime : Norm Shift Conduct :=
  { source := naputakSrc "čl. 5 st. 2"
    scope := fun s => s.especiallyHardJob = true ∧ s.workingTimeExpired = true
    deontic := .duty fun _ c => c.stays = false }

/-- Witness: a laboratory technician of the microbiology laboratory of a public hospital of the Županija finishes the
shift that completes the full working time; the technician of the next shift does not come. -/
def witness : Shift :=
  { healthWorker := true, workingTimeExpired := true, replacementCame := false, especiallyHardJob := true }

theorem collide (h : Determined [safety] witness) : Collide mayNotLeave noOvertime witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, h safety (List.Mem.head _)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun c ⟨h1, h2⟩ => by simp only at h1 h2; rw [h1] at h2; exact Bool.noConfusion h2⟩

/-- The witness in words: a laboratory technician of the microbiology laboratory of a public hospital finishes the
shift; the next shift's technician does not come, and the institution determines that leaving the laboratory would put
at risk the safety of care (pending urgent analyses). Under law čl. 68 st. 7 the technician may not leave until the
replacement comes; under Naputak čl. 5 st. 2 a worker on the jobs of čl. 5 st. 1, among them 'poslovi u
mikrobiološkom laboratoriju', may not work overtime on them, and staying beyond full working time is overtime (Zakon o
radu čl. 38 st. 1). No conduct honours both. The Naputak is a bylaw of the law of the same canton and neither yields, so
no reconciling rule decides (*lex superior* names the law). The theorem rests on the institution's determination of
`safety`. -/
theorem conflict (h : Determined [safety] witness) : GenuineConflict mayNotLeave noOvertime :=
  ⟨witness, collide h, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: a worker who is not on a job of Naputak čl. 5 st. 1 may stay (and must): nothing collides. -/
theorem no_collision_ordinary_job (s : Shift) (h : s.especiallyHardJob = false) :
    ¬ Collide mayNotLeave noOvertime s := by
  intro ⟨_, ⟨⟨hj, _⟩, _⟩, _⟩
  rw [h] at hj
  exact Bool.noConfusion hj

/-- Control: once the replacement has come the law's duty is spent; nothing collides. -/
theorem no_collision_replaced (s : Shift) (h : s.replacementCame = true) :
    ¬ Collide mayNotLeave noOvertime s := by
  intro ⟨⟨⟨_, _, hr, _⟩, _⟩, _, _⟩
  rw [h] at hr
  exact Bool.noConfusion hr

end BihLaw.Findings.Bih0575
