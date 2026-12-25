import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1432, cross-check (MH-1341)

Second formalization, written without reading `BihLaw.Findings.Bih1432` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1341 and the texts in `corpus/`.

**The texts.**

* K10 čl. 6 st. 1 (as 1/24 wrote it): "… i tako utvrđeni iznos uvećava se za 0,5 % za svaku započetu godinu staža osiguranja, s tim da
  ukupno povećanje ne može biti veće od 20 %."
* FBiH čl. 31 st. 1: "Visina i način ostvarivanja plaća … policijskih službenika u kantonalnim ministarstvima unutrašnjih poslova …,
  utvrdit će se kantonalnim propisom koji će sadržavati načela iz člana 4. ovog zakona i biti usklađen sa … čl. 6., 7. i 9. ovog zakona."
* FBiH čl. 7 st. 3: "Plaća iz stava 2. ovog člana se povećava za 0,5 % za svaku punu godinu radnog staža, s tim da ukupno povećanje ne
  može biti veće od 20 %." Čl. 6 st. 1 makes this increase a part of the basic salary.

**Readings.**

* The conduct is the rate of the increase, in tenths of a percent (0,5 % = 5, 20 % = 200). The amount it is applied to is left out: each
  article fixes the rate by itself.
* 'Usklađen' is read as giving the cantonal officer the increase čl. 7 st. 3 fixes. The article states a rate, not a minimum or a maximum.
  Were it a maximum the conflict would remain (`conflict_if_maximum`); were it only a minimum, it would not (`no_collision_if_minimum`).
* 'Staž osiguranja' and 'radni staž' are two records, kept apart. K10 Zakon o policijskim službenicima čl. 104 st. 1 counts 12 months of
  police work as 16 months of insurance service, so for an officer the first is normally the longer; the witness has this. The clash is
  not due to that alone: with equal records it stays (`conflict_equal_records`, `collide_zapoceta`).

**After the comparison (MH-1341).** The first module holds 'usklađen' to be an open term, and it is right that the text does not decide
it: čl. 31 st. 1 leaves the 'visina' of pay to the canton, and it asks for alignment with čl. 9 in the same words, though čl. 33 lets the
canton set other coefficients. So `conflict` here holds on the reading above, not on the text alone. The finding stays a candidate, as its
twin BIH-1310.
-/

namespace BihLaw.Findings.Bih1432CrossCheck

open BihLaw

/-- Zakon o plaćama i naknadama policijskih službenika Kantona 10, the text with 1/24 applied. -/
def k10 (clan : String) : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Kantona 10"
    gazette := "Narodne novine Hercegbosanske županije 8/22, 1/24", article := clan }

/-- Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine. -/
def fbih (clan : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/10", article := clan }

/-- A length of service: completed years and the days of the year begun after them. -/
structure Staz where
  punihGodina : Nat
  danaZapocete : Nat
  deriving Repr, DecidableEq

/-- Years started: the completed ones and the one begun, if any. -/
def Staz.zapocetih (t : Staz) : Nat := t.punihGodina + (if t.danaZapocete = 0 then 0 else 1)

/-- A person whose pay is computed. -/
structure Situation where
  /-- employee of the K10 internal affairs bodies with police powers (K10 čl. 2 tač. a; FBiH čl. 31 st. 1) -/
  policijskiSluzbenikK10 : Bool
  stazOsiguranja : Staz
  radniStaz : Staz
  deriving Repr, DecidableEq

/-- 0,5 % for each year, 20 % at most; in tenths of a percent. -/
def povecanje (godina : Nat) : Nat := min (5 * godina) 200

/-- K10 čl. 6 st. 1: a K10 police officer; 0,5 % for each **started** year of insurance service, 20 % at most. In force since
31. 1. 2024 (1/24). -/
def kanton : Norm Situation Nat where
  source := k10 "čl. 6 st. 1"
  enacted := 20240131
  scope s := s.policijskiSluzbenikK10 = true
  deontic := .duty fun s stopa => stopa = povecanje s.stazOsiguranja.zapocetih

/-- FBiH čl. 31 st. 1 with čl. 7 st. 3: a police officer of a cantonal ministry, here of K10; 0,5 % for each **full** year of service,
20 % at most. -/
def federacija : Norm Situation Nat where
  source := fbih "čl. 31 st. 1; čl. 7 st. 3"
  enacted := 20100730
  scope s := s.policijskiSluzbenikK10 = true
  deontic := .duty fun s stopa => stopa = povecanje s.radniStaz.punihGodina

/-- An officer with ten years and three months of police work, 123 months, which count as 164 months of insurance service (čl. 104 st. 1 of
the police officers law): thirteen years and eight months. The days are those of 3 and 8 months of 30 days. -/
def svjedok : Situation := ⟨true, ⟨13, 240⟩, ⟨10, 90⟩⟩

/-- An officer whose two records are equal: ten years and 90 days. -/
def svjedokJednako : Situation := ⟨true, ⟨10, 90⟩, ⟨10, 90⟩⟩

/-- Whatever the service, the two rates clash as soon as they differ. -/
theorem collide_of_ne {s : Situation} (h : s.policijskiSluzbenikK10 = true)
    (hne : povecanje s.stazOsiguranja.zapocetih ≠ povecanje s.radniStaz.punihGodina) :
    Collide kanton federacija s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, fun _ hc => hne (hc.1.symm.trans hc.2)⟩

/-- A K10 officer has ten years and three months of police work, counted as thirteen years and eight months of insurance service. The
canton's law adds 7 % (fourteen started years), the federal rule 5 % (ten full years). Both govern the pay of an officer of the cantonal
ministry; the laws are of two legal orders, neither yields. -/
theorem conflict : GenuineConflict kanton federacija :=
  ⟨svjedok, collide_of_ne rfl (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- With equal records only 'started' against 'full' is left: 5,5 % against 5 %. -/
theorem conflict_equal_records : GenuineConflict kanton federacija :=
  ⟨svjedokJednako, collide_of_ne rfl (by decide), unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Equal records with a year begun and fewer than 40 full years always clash. -/
theorem collide_zapoceta (n d : Nat) (hd : d ≠ 0) (hn : n < 40) :
    Collide kanton federacija ⟨true, ⟨n, d⟩, ⟨n, d⟩⟩ :=
  collide_of_ne rfl (by simp only [povecanje, Staz.zapocetih, hd, if_false]; omega)

/-- Control: on the day a year is completed, and from 40 years on, the two rates are the same. -/
theorem same_rate (n d : Nat) (h : d = 0 ∨ 40 ≤ n) :
    povecanje (Staz.zapocetih ⟨n, d⟩) = povecanje n := by
  simp only [povecanje, Staz.zapocetih]
  split <;> omega

/-- Read as a maximum, the federal rate still clashes with the cantonal one. -/
theorem conflict_if_maximum : GenuineConflict kanton
    { federacija with deontic := .duty fun s stopa => stopa ≤ povecanje s.radniStaz.punihGodina } := by
  refine ⟨svjedok, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c hc
  have h1 : c = 70 := hc.1
  have h2 : c ≤ 50 := hc.2
  omega

/-- Control: read as a mere minimum, which its words do not say, it would not clash where the two records are equal. -/
theorem no_collision_if_minimum (t : Staz) : ¬ Collide kanton
    { federacija with deontic := .duty fun s stopa => povecanje s.radniStaz.punihGodina ≤ stopa } ⟨true, t, t⟩ := by
  intro h
  refine h.2.2 (povecanje t.zapocetih) ⟨rfl, ?_⟩
  show povecanje t.punihGodina ≤ povecanje t.zapocetih
  simp only [povecanje, Staz.zapocetih]
  omega

end BihLaw.Findings.Bih1432CrossCheck
