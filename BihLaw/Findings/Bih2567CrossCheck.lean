import BihLaw.Defeasible

/-!
# BIH-2567, cross-check (MH-3989): increase of pay for doing the work of a vacant post in the ŽZH interior ministry

Collective agreement 20/24 čl. 39 st. 6 (at most 30%) against čl. 48 st. 1 and 4 of the canton's law on civil
servants (up to 50%, fixed in the ruling of the head of the body). Written without opening the first formalization.
-/

namespace BihLaw.Findings.Bih2567CrossCheck

open BihLaw

/-- Who does the work. Police officers are outside the civil servants' law (čl. 5 st. 5 as printed), and čl. 39 st. 6
of the agreement does not name them. -/
inductive Staff where
  | civilServant
  | employee
  | policeOfficer
  deriving DecidableEq

/-- Why the post has to be covered. -/
inductive Ground where
  /-- 'podnesen zahtjev za raspisivanje javnog natječaja', until the procedure ends -/
  | competitionRequested
  /-- 'proveden javni natječaj, ali se nije mogla izvršiti popuna' -/
  | competitionFailed
  /-- 'na dužem bolovanju ili porodiljskom odsustvu i drugim slučajevima odsutnosti s posla' -/
  | holderAbsent
  /-- none of these: the post is merely topped up ('nadopuna') -/
  | other
  deriving DecidableEq

/-- Someone who does the work of another post, when the increase is fixed. -/
structure Cover where
  /-- the day, as YYYYMMDD -/
  day : Nat
  staff : Staff
  /-- works in the Ministry of the Interior of ŽZH (agreement čl. 1) -/
  inMinistry : Bool
  /-- the post covered is a civil servant's ('radno mjesto državnog službenika') -/
  civilServantPost : Bool
  /-- 'ne može popuniti … zbog nemogućnosti osiguravanja kadrova' -/
  noStaffAvailable : Bool
  ground : Ground
  /-- how many days the work lasts -/
  days : Nat
  /-- the work is within the six months of čl. 48 st. 3 -/
  withinSixMonths : Bool
  /-- a ruling (and in the ministry the superior's order, čl. 39 st. 7) assigns the work -/
  ruling : Bool

def agreementSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
    act := "Kolektivni ugovor za djelatnike u Ministarstvu unutarnjih poslova Županije Zapadnohercegovačke"
    gazette := "Narodne novine Županije Zapadnohercegovačke 20/24"
    article := "čl. 39 st. 6" }

def lawSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13"
    article := "čl. 48 st. 1, 4" }

/-- Čl. 39 st. 6: 'Državnim službenicima i namještenicima koji obavljaju poslove upražnjenog radnog mjesta
(odsutnost zbog bolovanja, godišnjeg odmora ili drugih okolnosti) odnosno nadopune, dulje od 30 dana, plaća se može
uvećati do 30%.' St. 7: on the superior's order the minister gives the ruling. In force from 11. 9. 2024 (čl. 67). -/
def AgreementScope (s : Cover) : Prop :=
  20240911 ≤ s.day ∧ s.inMinistry = true ∧ s.staff ≠ .policeOfficer ∧ 30 < s.days ∧ s.ruling = true

/-- Čl. 48 st. 1 with st. 2 to 4: the post cannot be filled for want of staff, a case of st. 2, at most six months, a
ruling of the head of the body. Čl. 57 st. 1 f) of the pay law 14/26 ends these provisions for the cantonal bodies on
the day it applies, 1. 6. 2026 (its čl. 60). -/
def LawScope (s : Cover) : Prop :=
  20081118 ≤ s.day ∧ s.day < 20260601 ∧ s.staff = .civilServant ∧ s.civilServantPost = true ∧
    s.noStaffAvailable = true ∧ s.ground ≠ .other ∧ s.withinSixMonths = true ∧ s.ruling = true

/-- The agreement as a limit on the increase fixed (in percent of the salary). -/
def agreement : Norm Cover Nat :=
  { source := agreementSource, enacted := 20240911, scope := AgreementScope
    deontic := .duty fun _ percent => percent ≤ 30 }

/-- The law: 'ima pravo na povećanje plaće do 50%, u ovisnosti od obujma posla'; 'U tom rješenju se utvrđuje … procent
povećanja plaće prema stavku 1.' The head of the body (here the minister) may fix any percentage up to 50. -/
def law : Norm Cover Nat :=
  { source := lawSource, enacted := 20081118, scope := LawScope
    deontic := .permission fun _ percent => percent ≤ 50 }

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The whole class: wherever both articles govern, 40% is allowed by the one and barred by the other. -/
theorem collide_of {s : Cover} (ha : AgreementScope s) (hl : LawScope s) : Collide agreement law s :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hl, 40,
    (by decide : (40 : Nat) ≤ 50), (by decide : ¬ (40 : Nat) ≤ 30)⟩

/-- 2 March 2026: a civil servant of the ministry does, for 90 days and by a ruling, also the work of a civil servant
on long sick leave, for whom no replacement can be found. -/
def witness : Cover :=
  { day := 20260302, staff := .civilServant, inMinistry := true, civilServantPost := true
    noStaffAvailable := true, ground := .holderAbsent, days := 90, withinSixMonths := true, ruling := true }

theorem witness_agreement : AgreementScope witness := by unfold AgreementScope; decide
theorem witness_law : LawScope witness := by unfold LawScope; decide

/-- **Conflict.** The witness is a civil servant of the ministry covering an absent colleague's post for more than 30
days (agreement) and within six months by a ruling, no staff being available (law). The law lets the ruling give 40%
where the extent of the work calls for it; the agreement stops at 30%. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_of witness_agreement witness_law, unsettled⟩

/-- The same where the post stayed empty after a public competition. -/
theorem conflict_after_failed_competition :
    GenuineConflictAt agreement law { witness with ground := .competitionFailed } :=
  ⟨collide_of (by unfold AgreementScope; decide) (by unfold LawScope; decide), unsettled⟩

/-- The law is the norm to apply (*lex superior*). -/
theorem law_prevails : PrevailsBy .superior law agreement :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-! ## Controls -/

/-- The law read as a right to the percentage `fit s` that the extent of the work calls for, not as a choice: the
norms still collide wherever that is above 30%. -/
theorem collide_if_right_by_extent (fit : Cover → Nat) {s : Cover} (ha : AgreementScope s) (hl : LawScope s)
    (h : 30 < fit s) :
    Collide agreement { law with deontic := .duty fun s percent => percent = fit s } s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hl, ?_⟩
  intro c ⟨h1, h2⟩
  have h1 : c ≤ 30 := h1
  have h2 : c = fit s := h2
  omega

/-- From 1 June 2026 čl. 48 no longer governs in the cantonal bodies. -/
theorem no_collision_from_june_2026 {s : Cover} (h : 20260601 ≤ s.day) : ¬ Collide agreement law s := by
  intro hc
  have := hc.2.1.1.2.1
  omega

/-- Were both only upper limits, 30% would keep both. -/
theorem no_collision_if_both_limits (s : Cover) :
    ¬ Collide agreement { law with deontic := .duty fun _ percent => percent ≤ 50 } s :=
  fun hc => hc.2.2 30 ⟨(by decide : (30 : Nat) ≤ 30), (by decide : (30 : Nat) ≤ 50)⟩

/-- Čl. 54 of the law ('Na državnog službenika primjenjuju se … kolektivni ugovori …, osim ako ovim Zakonom nije
drugačije utvrđeno') read as a clause by which the agreement gives way: the pair is settled for the law. The method
reads such a clause of the law as naming the norm to apply, the agreement being made for the very persons the law
governs (`docs/method/conflicts--pay-and-collective-agreements.md`). -/
theorem settled_if_art54_is_a_proviso :
    Settled law { agreement with yields := fun src => src.act = lawSource.act } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => cases (h.2.1 : Rank.bylaw = Rank.law)
  | posterior => cases (h.2.1 : Rank.bylaw = Rank.law)
  | express => exact h.elim id (fun h => h.1)
  | superior => exact h.2 rfl

/-- The agreement's own clause ('primjenjuje se za uposlenika najpovoljnije pravo', čl. 3 st. 3) read as an exception
of its limit wherever the law gives more: nothing collides. The clause stands in the lower act, so by the method it
does not settle a clash with a law. -/
theorem no_collision_if_most_favourable (s : Cover) :
    ¬ Collide { agreement with
        exceptions := [{ source := { agreementSource with article := "čl. 3 st. 3" }, holds := LawScope }] } law s :=
  fun hc => hc.1.2 _ (List.mem_singleton.2 rfl) hc.2.1.1

end BihLaw.Findings.Bih2567CrossCheck
