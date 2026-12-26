import BihLaw.Defeasible

/-!
# BIH-3146: child of a naturalised parent: procedure discontinued without proof that the foreign citizenship ended (RS evidence rulebook 86/14 čl. 8 st. 1, čl. 9 st. 3) vs acquires citizenship without that condition (Zakon o državljanstvu RS čl. 15 st. 1)

Formalized in MH-2174. Zakon o državljanstvu Republike Srpske (59/14); Правилник о начину прибављања доказа … (86/14).

* Law čl. 15 st. 1: 'Dijete mlađe od 18 godina stiče državljanstvo Republike Srpske: a) ako su oba roditelja stekla državljanstvo Republike Srpske
  prirođenjem ili b) ako dijete ima odobren privremeni ili stalni boravak na teritoriji Republike Srpske, a jedan je roditelj stekao državljanstvo
  Republike Srpske prirođenjem ili v) ako je samo jedan roditelj stekao državljanstvo … prirođenjem, dok je drugi bez državljanstva ili nepoznatog
  državljanstva, a dijete je stalno nastanjeno u inostranstvu.' St. 2: 'Ako je dijete navršilo 14 godina života, … potreban je njegov pristanak.'
* Law čl. 11 st. 2: 'Sticanje državljanstva prirođenjem se neće odobriti, iako podnosilac zahtjeva ispunjava uslove …', on grounds of danger or interest.
* Rulebook čl. 8 st. 1: 'Страном држављанину … који је поднио захтјев … у смислу одредаба чл. 11, 12, 13, 15. и 28. Закона … издаје се гаранција да ће стећи
  држављанство Републике Српске ако испуњава Законом прописане услове и ако му престане раније (страно) држављанство.' St. 2: the submission holds the
  request for the guarantee or for exemption from it.
* Rulebook čl. 9 st. 3: 'Ако лице из члана 8. овог правилника не достави доказ о престанку ранијег држављанства у року важења гаранције, поступак се
  обуставља, осим у случају из члана 11. став 2. овог правилника.' Čl. 10 st. 1: the guarantee is valid for two years. Čl. 11 st. 1: a foreigner from a
  state with a treaty on dual citizenship obtains none.

**Čl. 15 does not bring in the conditions of čl. 11 st. 1.** Čl. 13, 16, 17 and 28 say so where they rely on them; čl. 15 does not. With tač. a (18 years, or
16 with emancipation) it would keep almost no case (`dead_if_article11_conditions`). Čl. 26 tač. v speaks of the conditions of each article by itself.
Čl. 11 st. 2 speaks of every naturalisation (čl. 5 lists no other head for čl. 15), so it is an exception here, as čl. 9 st. 2 of the state law in BIH-2318.

**The other readings.** If čl. 15 is read with the end of the foreign citizenship as a condition (čl. 4 of the state law lets citizens hold another citizenship only
under a treaty), nothing collides (`no_collision_if_loss_required`); the RS law writes that condition where it wants it (čl. 11 tač. đ, 12 tač. b). Without
a guarantee čl. 9 st. 3 has no term to run (`no_collision_without_guarantee`).

**Priority.** A bylaw against the law it executes (its preamble names čl. 11 st. 3, 12 st. 2, 16 and 28 st. 2): ranks differ, neither gives way in its
text. Those articles let the minister regulate 'pribavljanje dokaza' in detail, not change a condition. They do not name čl. 15 at all.

Modelling choices.
* Conduct: how the ministry closes the procedure (law čl. 31 st. 1: it rules on this acquisition too).
* The determination under čl. 11 st. 2 is an `OpenTerm`; the theorem takes as given that the ministry does not find it met.
-/

namespace BihLaw.Findings.Bih3146

open BihLaw

/-- The three cases of čl. 15 st. 1. -/
inductive Family where
  /-- tač. a: both parents naturalised -/
  | bothNaturalised
  /-- tač. b: one parent naturalised, the child has a granted temporary or permanent stay in Republika Srpska -/
  | oneNaturalisedChildStays
  /-- tač. v: only one naturalised, the other stateless or of unknown citizenship, the child settled abroad -/
  | oneNaturalisedOtherStateless
  /-- none of them -/
  | other
  deriving DecidableEq, Repr

/-- A child's application, when the ministry closes the procedure. -/
structure Application where
  /-- the child's age in years -/
  age : Nat
  family : Family
  /-- the child consented -/
  consent : Bool
  /-- the child has a foreign citizenship -/
  foreignCitizen : Bool
  /-- of a state with a treaty on dual citizenship (rulebook čl. 11 st. 1) -/
  treatyState : Bool
  /-- allowed to keep the citizenship and freed from the guarantee (rulebook čl. 11 st. 2) -/
  freed : Bool
  /-- days since the guarantee came into force, if one was issued -/
  guaranteeAge : Option Nat
  /-- proof that the foreign citizenship ended was handed in -/
  proofOfEnd : Bool
  deriving Repr

/-- How the procedure is closed. -/
inductive Outcome where
  | granted
  | refused
  | discontinued
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем",
    gazette := "Službeni glasnik Republike Srpske 86/14", article }

/-- Law čl. 11 st. 2. -/
def againstInterests : OpenTerm Application :=
  { term := "ako postoje osnovani razlozi za sumnju da bi se sticanjem državljanstva po tom zahtjevu ugrozila bezbjednost Bosne i Hercegovine i Republike Srpske i javni red i mir ili ako sticanje državljanstva prirođenjem nije u skladu sa interesima Bosne i Hercegovine i Republike Srpske iz nekog drugog razloga utvrđenog u samom postupku"
    source := law "čl. 11 st. 2"
    decidedBy := "the Ministry of Administration and Local Self-Government, which decides on the application (čl. 31 st. 1), under review by the court"
    why := "an overall assessment of the applicant's situation; the law gives no closed list of reasons" }

/-- Čl. 15 (quoted above), with `extra` for a further condition a reading may add. Conditions encoded: under 18; one of the three family cases;
consent from 14 on. Exception: čl. 11 st. 2. Compliant: citizenship is granted. -/
def acquiresWith (extra : Application → Prop) : Norm Application Outcome :=
  { source := law "čl. 15 st. 1"
    scope := fun s => s.age < 18 ∧ s.family ≠ .other ∧ (14 ≤ s.age → s.consent = true) ∧ extra s
    exceptions := [{ source := law "čl. 11 st. 2", holds := againstInterests.Holds }]
    deontic := .duty fun _ o => o = .granted }

def acquires : Norm Application Outcome := acquiresWith fun _ => True

/-- Rulebook čl. 9 st. 3 with čl. 8 st. 1, 10 st. 1 and 11 st. 1 (quoted above). Conditions encoded: a foreign citizenship; an application under čl. 15 of
the law, the ground looked at here; a guarantee was issued and its two years (730 days) are over; no proof. Exceptions: čl. 11 st. 2 (named in the
paragraph) and st. 1. Compliant: the procedure is discontinued. -/
def discontinue : Norm Application Outcome :=
  { source := rulebook "čl. 9 st. 3"
    scope := fun s => s.foreignCitizen = true ∧ (∃ d, s.guaranteeAge = some d ∧ 730 < d) ∧ s.proofOfEnd = false
    exceptions := [{ source := rulebook "čl. 11 st. 2", holds := fun s => s.freed = true },
      { source := rulebook "čl. 11 st. 1", holds := fun s => s.treatyState = true }]
    deontic := .duty fun _ o => o = .discontinued }

/-- A Turkish boy of ten in Banja Luka with a permanent stay, whose mother was naturalised in Republika Srpska. The guarantee came into force two years
and two months ago; no proof that his Turkish citizenship ended. -/
def banjaLuka : Application := ⟨10, .oneNaturalisedChildStays, false, true, false, false, some 790, false⟩

theorem discontinue_applies : discontinue.applies banjaLuka := by
  refine ⟨⟨rfl, ⟨790, rfl, by decide⟩, rfl⟩, fun e he hh => ?_⟩
  cases he with
  | head => exact Bool.noConfusion hh
  | tail _ h => cases h with
    | head => exact Bool.noConfusion hh
    | tail _ h' => cases h'

theorem acquires_applies (h : ¬ againstInterests.Holds banjaLuka) : acquires.applies banjaLuka := by
  refine ⟨⟨by decide, by decide, fun h => absurd h (by decide), trivial⟩, fun e he hh => ?_⟩
  cases he with
  | head => exact h hh
  | tail _ h' => cases h'

/-- Witness: `banjaLuka`. The law gives him citizenship on his mother's naturalisation and his stay; the rulebook discontinues his procedure for want of
proof that he lost the citizenship he has. Taken as given: the ministry finds no danger and no contrary interest (čl. 11 st. 2). -/
theorem conflict (h : ¬ againstInterests.Holds banjaLuka) : GenuineConflict discontinue acquires :=
  ⟨banjaLuka,
    ⟨discontinue_applies, acquires_applies h, fun _ ⟨h₁, h₂⟩ => Outcome.noConfusion (h₁.symm.trans h₂)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Why čl. 15 cannot mean the conditions of čl. 11 st. 1 as well: with 18 years (tač. a, emancipation aside) it would have no case. -/
theorem dead_if_article11_conditions (s : Application) : ¬ (acquiresWith fun s => 18 ≤ s.age).scope s := by
  intro ⟨h, _, _, h'⟩
  exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h h')

/-- Control: if čl. 15 asked for the end of the foreign citizenship, nothing would collide. -/
theorem no_collision_if_loss_required (s : Application) :
    ¬ Collide discontinue (acquiresWith fun s => s.foreignCitizen = true → s.proofOfEnd = true) s :=
  fun ⟨hd, hr, _⟩ => Bool.noConfusion (hd.1.2.2.symm.trans (hr.1.2.2.2 hd.1.1))

/-- Control: nor where no guarantee was issued. -/
theorem no_collision_without_guarantee (s : Application) (h : s.guaranteeAge = none) : ¬ Collide discontinue acquires s := by
  intro ⟨hd, _, _⟩
  obtain ⟨d, hs, _⟩ := hd.1.2.1
  exact Option.noConfusion (h.symm.trans hs)

end BihLaw.Findings.Bih3146
