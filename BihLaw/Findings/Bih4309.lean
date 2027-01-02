import BihLaw.Findings.Bih4308

/-!
# BIH-4309: maintenance help in Posavina Canton for a person who nurses a relative and turns down a job

The federal right (FZ čl. 22, 23), the applicant, the reading of FZ čl. 19 st. 2 and the reasons why the help is the federal allowance are in
`BihLaw/Findings/Bih4306.lean`; the cantonal rule on a job turned down (KZ čl. 21, 23) and its exemptions (čl. 24, 25) in `BihLaw/Findings/Bih4308.lean`.

* FZ čl. 23 item 7 counts as prevented from working a 'lice koje u porodici njeguje lice sa invaliditetom ili teško oboljelo lice, ukoliko je utvrđeno da je tom licu
  prijeko potrebna pomoć i njega od strane drugog lica'. No reference to other regulations limits it, so the doubt of BIH-4308 does not arise: the proof holds on
  both readings of item 3.
* KZ čl. 24 exempts, among those who nurse, only the parent of a 'teže tjelesno ili mentalno oštećeno ili psihički bolesno dijete pod roditeljskom skrbi'.

**The canton does not add a condition here but defines one that FZ has itself defined** ('u smislu ovog zakona, smatra se'), as in BIH-4412 and BIH-4469. KZ has no words that bring
the cases of FZ čl. 23 into čl. 24 (`Bih4308.no_collision_if_federal_cases_exempt`). KZ čl. 23 knows no good reason for turning a job down: 'odbije ponuđeno zaposlenje neovisno o
stručnoj spremi'. If the nursing were such a reason, nothing would collide (`no_collision_if_nursing_excuses`).
-/

namespace BihLaw.Findings.Bih4309

open BihLaw
open BihLaw.Findings.Bih4306
open BihLaw.Findings.Bih4308 (jobRefused jobRefusedWith exempt24)

/-- Witness: an unmarried woman of 40, fit for work, who lives in Domaljevac with her gravely ill father and nurses him; it is established that he needs another person's
help. The household has an income of 60 KM a month, where 112 KM are regarded as enough for two adults in a family (KZ čl. 16: twice 80 % of 70 KM), and no relative is able to
maintain her. She is registered as unemployed and turns down an offered job to go on nursing him. -/
def nurse : Applicant :=
  { witness with
    age := 40, nursesRelative := true, income := 6000, enough := 11200, ownsRegisteredCar := false, registeredUnemployed := true
    refusedJob := true }

theorem nurse_barred : jobRefused.applies nurse := by
  refine ⟨.inl ⟨rfl, rfl⟩, ?_⟩
  intro e h
  simp only [jobRefused, jobRefusedWith, bar, exempt24, List.nil_append, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h | h <;> subst h <;> simp [nurse, witness]

/-- The federal law counts her as prevented from working and gives the right; the canton deems her able to maintain herself and refuses it. -/
theorem conflict (r : Item3) : GenuineConflict (allowance r) jobRefused :=
  genuine_of_applies (s := nurse) (allowance_applies rfl (.inr (.inr (.inr (.inr (.inr (.inr rfl)))))) (by decide) rfl rfl rfl rfl) nurse_barred

/-- Control: if nursing a relative excused turning a job down, the canton would not bar the right of anyone who nurses, and nothing would collide for them. -/
theorem no_collision_if_nursing_excuses (r : Item3) (s : Applicant) (h : s.nursesRelative = true) :
    ¬ Collide (allowance r) (jobRefusedWith [{ source := cantonal "čl. 23", holds := fun s => s.nursesRelative = true }]) s :=
  fun ⟨_, hb, _⟩ => hb.2 _ (.head _) h

end BihLaw.Findings.Bih4309
