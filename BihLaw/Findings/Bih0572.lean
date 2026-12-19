import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0572: a legal person over one large-class limit and under the micro and small limits: medium by čl. 5 st. 6, so its statements are subject to mandatory audit (čl. 57 st. 2), and micro or small by čl. 5 st. 3–4, so it may decide whether they are audited (čl. 57 st. 7) (FBiH Zakon o računovodstvu i reviziji, 15/21)

Zakon o računovodstvu i reviziji u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 15/21; no amendment
in `corpus/`). Formalized in MH-620.

Čl. 5 st. 3: 'U mikro pravna lica razvrstavaju se ona pravna lica koja na dan sačinjavanja finansijskih izvještaja ne
prelaze granične vrijednosti najmanje dva od sljedećih kriterija: a) prosječna vrijednost poslovne imovine na kraju
poslovne godine je do 350.000,00 KM; b) ukupan godišnji prihod je do 700.000,00 KM; c) prosječan broj zaposlenih u
godini za koju se podnosi finansijski izvještaj je do devet.' St. 4 (small) has the same words with 4.000.000,00 KM,
8.000.000,00 KM and 49. St. 5: 'U srednja pravna lica razvrstavaju se ona pravna lica koja na dan sačinjavanja
finansijskih izvještaja prelaze dva kriterija iz stava (4) ovog člana, ali ne prelaze granične vrijednosti najmanje dva
od sljedećih kriterija: a) … do 20.000.000,00 KM; b) … do 40.000.000,00 KM; c) … do 249.' St. 6: 'U srednja pravna lica
razvrstavaju se i ona koja prelaze graničnu vrijednost jednog od kriterija iz stava (7) ovog člana.' St. 7: 'U velika
pravna lica razvrstavaju se ona pravna lica koja na dan sastavljanja finansijskih izvještaja prelaze granične
vrijednosti najmanje dva od sljedećih kriterija: a) … je 20.000.000,00 KM; b) … je 40.000.000,00 KM; c) … je 249.'
St. 8: 'Velikim pravnim licima, neovisno od kriterija iz st. (3), (4), (5), (6) i (7) smatraju se banke, … i druge
finansijske organizacije.' Čl. 57 st. 2: 'Obaveznoj reviziji podliježu finansijski izvještaji i konsolidovani
finansijski izvještaji pravnih lica razvrstanih u velika i srednja pravna lica.' Čl. 57 st. 7: 'Pravna lica koja se
razvrstavaju, u skladu sa članom 5. ovog zakona u mikro i mala, mogu odlučiti da se revizija njihovih finansijskih
izvještaja vrši u skladu sa odredbama ovog zakona.'

Modelling choices.
* Situation: a legal person in one business year, with the three measures of čl. 5 st. 1 as čl. 5 st. 10 computes
  them on the day the statements are made (assets and revenue in fening, the average number of employees as a whole
  number: a model restriction for both norms alike), and whether it is a financial organisation of st. 8. Conduct:
  whether its annual financial statements for the year are audited. For audit the class of that year counts (st. 9,
  second sentence).
* 'ne prelaze granične vrijednosti najmanje dva od sljedećih kriterija' is read as: at most one of the three figures
  exceeded. A figure 'do x' is exceeded above x; st. 7's bare 'je 20.000.000,00 KM' names the same limit as st. 5's
  'do 20.000.000,00 KM' and is exceeded above it. St. 5's 'prelaze dva kriterija iz stava (4)' is read as at least two.
* St. 6 is read as its words go: it adds ('i ona') to the medium class every legal person over one st. 7 limit; it does
  not take anyone out of st. 3 or 4. The other reading, that st. 6 is a special rule removing those persons from the
  micro and small classes, leaves no collision anywhere: `no_collision_on_special_reading`. `st6_adds_only_small`
  shows that st. 6 reaches beyond st. 5 and 7 only persons st. 4 makes small, the argument for that reading.
* St. 8 (financial organisations are large 'neovisno od kriterija iz st. (3), (4) …') is an `Exception` of st. 7's
  permission and part of st. 2's scope.
* Čl. 57 st. 7 ('mogu odlučiti da se revizija … vrši') is a permission: either an audit or none is lawful for micro and
  small persons. Čl. 57 st. 3 (public-interest entities, other special laws) adds duties; the witness is outside it.
* One act, no clause orders st. 2 and st. 7, and their scopes cross: `unsettled_within_act_of_incomparable`.
-/

namespace BihLaw.Findings.Bih0572

open BihLaw BihLaw.Patterns

/-- A legal person in one business year, as čl. 5 classifies it. -/
structure Person where
  /-- Average value of business assets (čl. 5 st. 10), in fening. -/
  assets : Nat
  /-- Total annual revenue, in fening. -/
  revenue : Nat
  /-- Average number of employees in the year (čl. 5 st. 10). -/
  employees : Nat
  /-- A bank, insurer, leasing company or other financial organisation of čl. 5 st. 8. -/
  financialOrg : Bool
  deriving Repr

/-- How many of the three figures (assets, revenue, employees) a person exceeds. -/
def exceeded (s : Person) (a r e : Nat) : Nat :=
  (if a < s.assets then 1 else 0) + (if r < s.revenue then 1 else 0) + (if e < s.employees then 1 else 0)

/-- Higher limits are exceeded no more often than lower ones. -/
theorem exceeded_anti (s : Person) {a a' r r' e e' : Nat} (ha : a ≤ a') (hr : r ≤ r') (he : e ≤ e') :
    exceeded s a' r' e' ≤ exceeded s a r e := by
  unfold exceeded
  split <;> split <;> split <;> split <;> split <;> split <;> omega

/-- Čl. 5 st. 3: at most one micro limit exceeded (350.000,00 KM, 700.000,00 KM, nine). -/
def micro (s : Person) : Prop := exceeded s (km 350000).val (km 700000).val 9 ≤ 1
/-- Čl. 5 st. 4: at most one small limit exceeded (4.000.000,00 KM, 8.000.000,00 KM, 49). -/
def small (s : Person) : Prop := exceeded s (km 4000000).val (km 8000000).val 49 ≤ 1
/-- The limits of st. 5 and st. 7 (20.000.000,00 KM, 40.000.000,00 KM, 249), exceeded. -/
def overLarge (s : Person) : Nat := exceeded s (km 20000000).val (km 40000000).val 249
/-- Čl. 5 st. 5: at least two small limits exceeded, at most one of st. 5's. -/
def medium5 (s : Person) : Prop := 2 ≤ exceeded s (km 4000000).val (km 8000000).val 49 ∧ overLarge s ≤ 1
/-- Čl. 5 st. 6: over one of the limits of st. 7. -/
def medium6 (s : Person) : Prop := 1 ≤ overLarge s
/-- Čl. 5 st. 7: over at least two of its limits. -/
def large7 (s : Person) : Prop := 2 ≤ overLarge s

instance (s : Person) : Decidable (micro s) := by unfold micro; infer_instance
instance (s : Person) : Decidable (small s) := by unfold small; infer_instance
instance (s : Person) : Decidable (medium5 s) := by unfold medium5; infer_instance
instance (s : Person) : Decidable (medium6 s) := by unfold medium6; infer_instance
instance (s : Person) : Decidable (large7 s) := by unfold large7; infer_instance

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o računovodstvu i reviziji u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 15/21", article }

/-- Čl. 5 st. 8: "Velikim pravnim licima, neovisno od kriterija iz st. (3), (4), (5), (6) i (7) smatraju se banke, …
i druge finansijske organizacije." A financial organisation is not classified micro or small. -/
def financialLarge : Exception Person :=
  { source := lawSrc "čl. 5 st. 8", holds := fun s => s.financialOrg = true }

/-- Čl. 57 st. 2: "Obaveznoj reviziji podliježu finansijski izvještaji i konsolidovani finansijski izvještaji pravnih
lica razvrstanih u velika i srednja pravna lica." With čl. 5 st. 5, 6, 7 and 8.

Conditions encoded: medium (st. 5 or st. 6) or large (st. 7 or st. 8). Compliant: the statements are audited. -/
def mandatoryAudit : Norm Person Bool :=
  { source := lawSrc "čl. 57 st. 2"
    scope := fun s => medium5 s ∨ medium6 s ∨ large7 s ∨ s.financialOrg = true
    deontic := .duty fun _ c => c = true }

/-- Čl. 57 st. 7: "Pravna lica koja se razvrstavaju, u skladu sa članom 5. ovog zakona u mikro i mala, mogu odlučiti
da se revizija njihovih finansijskih izvještaja vrši u skladu sa odredbama ovog zakona." With čl. 5 st. 3 and 4.

Conditions encoded: micro (st. 3) or small (st. 4); exception: st. 8. Allowed: the person decides, so an audit and no
audit are both lawful. -/
def optionalAudit : Norm Person Bool :=
  { source := lawSrc "čl. 57 st. 7"
    scope := fun s => micro s ∨ small s
    exceptions := [financialLarge]
    deontic := .permission fun _ _ => True }

/-- Witness: average business assets 25.000.000,00 KM, revenue 600.000,00 KM, four employees, not a financial
organisation. -/
def witness : Person := { assets := (km 25000000).val, revenue := (km 600000).val, employees := 4, financialOrg := false }

theorem witness_classes : micro witness ∧ small witness ∧ medium6 witness ∧ ¬ large7 witness ∧ ¬ medium5 witness := by
  decide

theorem optionalAudit_applies : optionalAudit.applies witness := by
  refine ⟨Or.inl witness_classes.1, ?_⟩
  intro e he
  simp only [optionalAudit, List.mem_singleton] at he
  subst he
  simp [financialLarge, witness]

theorem collide : Collide optionalAudit mandatoryAudit witness :=
  ⟨optionalAudit_applies,
    Norm.applies_of_no_exceptions rfl (Or.inr (Or.inl witness_classes.2.2.1)),
    ⟨false, trivial, fun h => Bool.noConfusion h⟩⟩

/-- A large company (st. 7 only): in st. 2's scope, not in st. 7's. -/
def bigCo : Person := { assets := (km 30000000).val, revenue := (km 50000000).val, employees := 300, financialOrg := false }
/-- A small shop: in st. 7's scope, not in st. 2's. -/
def shop : Person := { assets := (km 100000).val, revenue := (km 200000).val, employees := 2, financialOrg := false }

theorem incomparable :
    ¬ MoreSpecific optionalAudit mandatoryAudit ∧ ¬ MoreSpecific mandatoryAudit optionalAudit :=
  ⟨fun ⟨hsub, _⟩ => by
      have h := hsub shop (Or.inl (by decide))
      revert h; simp only [mandatoryAudit]; decide,
    fun ⟨hsub, _⟩ => by
      have h := hsub bigCo (Or.inr (Or.inr (Or.inl (by decide))))
      revert h; simp only [optionalAudit]; decide⟩

/-- The witness in words: a limited liability company holding real estate, not a public-interest entity nor a
financial organisation, has in 2026 average business assets of 25.000.000 KM, revenue of 600.000 KM and four employees.
It exceeds one micro limit (assets) and one small limit, so it is micro (st. 3) and small (st. 4); it exceeds one large
limit (assets above 20.000.000 KM), so st. 6 puts it in the medium class too, and not two, so it is not large. As
medium its statements are subject to mandatory audit (čl. 57 st. 2); as micro or small it may decide to have none
(čl. 57 st. 7). One act, crossing conditions (a large company is under st. 2 only, a small shop under st. 7 only), no
clause orders them: no reconciling rule decides. -/
theorem conflict : GenuineConflict optionalAudit mandatoryAudit :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl incomparable.1 incomparable.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Why st. 6 may be meant as a special rule: beyond st. 5 and st. 7 it reaches only persons st. 4 makes small. -/
theorem st6_adds_only_small (s : Person) (h6 : medium6 s) (h5 : ¬ medium5 s) (h7 : ¬ large7 s) : small s := by
  unfold medium6 medium5 large7 small overLarge exceeded at *
  simp only [km] at *
  by_cases a1 : 400000000 < s.assets <;> by_cases a2 : 2000000000 < s.assets <;>
  by_cases r1 : 800000000 < s.revenue <;> by_cases r2 : 4000000000 < s.revenue <;>
  by_cases e1 : 49 < s.employees <;> by_cases e2 : 249 < s.employees <;>
  simp only [a1, a2, r1, r2, e1, e2, if_true, if_false] at * <;> omega

/-- The other reading: st. 6 takes the persons it names out of the micro and small classes (an exception of st. 3–4).
Then no legal person is both under st. 2 and under st. 7, and nothing collides. -/
def st6Special : Exception Person := { source := lawSrc "čl. 5 st. 6", holds := medium6 }

def optionalAuditSpecial : Norm Person Bool :=
  { optionalAudit with exceptions := [financialLarge, st6Special] }

theorem no_collision_on_special_reading (s : Person) : ¬ Collide optionalAuditSpecial mandatoryAudit s := by
  rintro ⟨⟨hsc, hex⟩, ⟨hm, _⟩, _⟩
  have hf : ¬ s.financialOrg = true := fun h => hex financialLarge (by simp [optionalAuditSpecial]) h
  have h6 : ¬ medium6 s := fun h => hex st6Special (by simp [optionalAuditSpecial]) h
  simp only [optionalAuditSpecial, optionalAudit] at hsc
  simp only [mandatoryAudit] at hm
  have h7 : ¬ large7 s := fun h => h6 (Nat.le_trans (by decide) h)
  rcases hm with h5 | h | h | h
  · have hsm := exceeded_anti s (a := (km 350000).val) (a' := (km 4000000).val) (r := (km 700000).val)
      (r' := (km 8000000).val) (e := 9) (e' := 49) (by decide) (by decide) (by decide)
    unfold medium5 at h5
    rcases hsc with hmi | hsmall
    · unfold micro at hmi; omega
    · unfold small at hsmall; omega
  · exact h6 h
  · exact h7 h
  · exact hf h

end BihLaw.Findings.Bih0572
