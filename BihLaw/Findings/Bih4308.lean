import BihLaw.Findings.Bih4306

/-!
# BIH-4308: maintenance help in Posavina Canton for a woman in early pregnancy who turns down a job

The federal right (FZ čl. 22, 23), the applicant, the reading of FZ čl. 19 st. 2 and the reasons why the help is the federal allowance are in
`BihLaw/Findings/Bih4306.lean`. The cantonal rules (KZ):

* čl. 21 first item: no right for who 'može sam sebe uzdržavati'; čl. 23: 'Smatra se da u smislu članka 21. ovog Zakona osoba može sama sebe uzdržavati ako je uredno
  prijavljena službi za upošljavanje te odbije ponuđeno zaposlenje neovisno o stručnoj spremi ili, ukoliko i nije prijavljena službi za upošljavanje, a mlađa je od 65
  godina života i radno je sposobna, ima prilike makar na privremenim, sezonskim, povremenim i sličnim poslovima ostvariti sredstva …'
* čl. 24: 'Odredbe iz članka 23. ovog Zakona ne odnosi se na: - potpuno radno nesposobnu osobu - dijete od 15. do navršene 18. godine života, odnosno do završetka
  redovitog školovanja, - trudnicu nakon 12. tjedana trudnoće i rodilju do dva mjeseca nakon poroda, te roditelja koja čuva i odgaja dijete do godine dana života, troje i
  više djece do 7 godine života, ili teže tjelesno ili mentalno oštećeno ili psihički bolesno dijete pod roditeljskom skrbi.' Čl. 25: wholly unfit is also who is
  older than 65 or under 15.

**What 'u skladu sa propisima o radu' limits** in FZ čl. 23 item 3, 'žena za vrijeme trudnoće, porođaja i poslije porođaja, u skladu sa propisima o radu':

* *The whole pregnancy counts* (`Item3.wholePregnancy`, `conflict`). The item names pregnancy, childbirth and the time after it one by one; pregnancy and childbirth have
  limits of their own, and only 'poslije porođaja' needs the labour regulations to say how long it lasts. Those regulations themselves protect the woman 'za vrijeme
  trudnoće' from its start (FBiH Zakon o radu čl. 60 st. 1, 61 st. 1). Had the legislator meant the leave, it could have named it ('porođajno odsustvo').
* *Only the time of maternity leave counts* (`Item3.leaveOnly`, `no_collision_if_leave_only`). The words stand after the whole list, and the labour law gives the leave in nearly the
  same words: 'Za vrijeme trudnoće, porođaja i njege djeteta, žena ima pravo na porođajno odsustvo' (čl. 62 st. 1). The leave can begin 28 days before the expected
  birth (st. 2); until then an employed woman works, so a pregnant woman is not prevented from working either. By then KZ čl. 24 exempts her too.

No words of either law decide between the two. The finding therefore stays a candidate, whatever a cross-check proves.
-/

namespace BihLaw.Findings.Bih4308

open BihLaw
open BihLaw.Findings.Bih4306
open BihLaw.Findings.Bih2125 (federal)

/-- KZ čl. 24, with čl. 25 on who is wholly unfit for work (quoted above). -/
def exempt24 : List (Exception Applicant) :=
  [ { source := cantonal "čl. 24 alineja 1, čl. 25", holds := fun s => s.whollyUnfit = true ∨ 65 < s.age ∨ s.age < 15 },
    { source := cantonal "čl. 24 alineja 2", holds := fun s => 15 ≤ s.age ∧ (s.age < 18 ∨ s.regularSchooling = true) },
    { source := cantonal "čl. 24 alineja 3", holds := fun s => (∃ w, s.weeksPregnant = some w ∧ 12 ≤ w) ∨ s.twoMonthsAfterBirth = true },
    { source := cantonal "čl. 24 alineja 3"
      holds := fun s => s.caresForInfant = true ∨ s.threeSmallChildren = true ∨ s.caresForOwnImpairedChild = true } ]

/-- KZ čl. 21 first item with čl. 23 (quoted above). Conditions encoded: registered and an offered job turned down; or not registered, under 65, fit for work and with the
chance of casual earnings. Exceptions: KZ čl. 24, and `more`, further exemptions tried in a control. Shared with BIH-4309. -/
def jobRefusedWith (more : List (Exception Applicant)) : Norm Applicant Act :=
  bar "čl. 21 alineja 1, čl. 23"
    (fun s => (s.registeredUnemployed = true ∧ s.refusedJob = true) ∨
      (s.registeredUnemployed = false ∧ s.age < 65 ∧ s.whollyUnfit = false ∧ s.couldEarnCasually = true))
    (more ++ exempt24)

def jobRefused : Norm Applicant Act := jobRefusedWith []

/-- Witness: a woman of 24 living alone in Odžak, in the eighth week of her first pregnancy, without income and without relatives obliged and able to maintain her, registered
as unemployed, who turns down an offered job. -/
def pregnant : Applicant :=
  { witness with age := 24, weeksPregnant := some 7, ownsRegisteredCar := false, registeredUnemployed := true, refusedJob := true }

theorem pregnant_barred : jobRefused.applies pregnant := by
  refine ⟨.inl ⟨rfl, rfl⟩, ?_⟩
  intro e h
  simp only [jobRefused, jobRefusedWith, bar, exempt24, List.nil_append, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h | h <;> subst h <;> simp [pregnant, witness]

/-- If the whole pregnancy counts, the federal law takes her as prevented from working and gives the right; the canton deems her able to maintain herself and refuses it. -/
theorem conflict : GenuineConflict (allowance .wholePregnancy) jobRefused :=
  genuine_of_applies (s := pregnant) (allowance_applies rfl (.inr (.inr (.inl (.inl ⟨7, rfl⟩)))) (by decide) rfl rfl rfl rfl) pregnant_barred

/-- The other reading: if only the time of maternity leave counts, nothing collides for any woman whom FZ čl. 23 could cover only for her pregnancy, since from the 36th week
on KZ čl. 24 exempts her too. -/
theorem no_collision_if_leave_only (s : Applicant) (h1 : s.whollyUnfit = false) (h2 : s.age ≤ 65) (h3 : s.birthOrAfter = false)
    (h4 : s.caresForInfant = false) (h5 : 15 ≤ s.age) (h6 : s.regularSchooling = false) (h7 : s.lastingImpairment = false)
    (h8 : s.nursesRelative = false) : ¬ Collide (allowance .leaveOnly) jobRefused s := by
  intro ⟨ha, hb, _⟩
  rcases ha.1.1.2.1 with h | h | (h | h) | h | (h | h) | h | h
  · exact Bool.noConfusion (h1.symm.trans h)
  · omega
  · obtain ⟨w, hw, hl⟩ := h
    exact hb.2 _ (.tail _ (.tail _ (.head _))) (.inl ⟨w, hw, by omega⟩)
  · exact Bool.noConfusion (h3.symm.trans h)
  · exact Bool.noConfusion (h4.symm.trans h.1)
  · omega
  · exact Bool.noConfusion (h6.symm.trans h.1)
  · exact Bool.noConfusion (h7.symm.trans h)
  · exact Bool.noConfusion (h8.symm.trans h)

/-- The woman of the witness has no federal right on that reading. -/
theorem no_federal_right_if_leave_only : ¬ (allowance .leaveOnly).applies pregnant := by
  intro h
  have := h.1.1.2.1
  simp [PreventedFromWork, PregnancyCounts, pregnant, witness] at this

/-- Control: if everyone whom FZ čl. 23 counts as prevented from working were exempt from KZ čl. 23, nothing would collide. KZ has no words that say so. -/
theorem no_collision_if_federal_cases_exempt (r : Item3) (s : Applicant) :
    ¬ Collide (allowance r) (jobRefusedWith [{ source := federal "čl. 23", holds := PreventedFromWork r }]) s :=
  fun ⟨ha, hb, _⟩ => hb.2 _ (.head _) ha.1.1.2.1

end BihLaw.Findings.Bih4308
