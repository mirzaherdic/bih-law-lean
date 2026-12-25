import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1582, cross-check (MH-1448)

Second formalization, written without reading `BihLaw.Findings.Bih1582` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1448 and the texts in `corpus/`.

**The texts.**

* Execution law for 2026 čl. 58 st. 2: "Aproprijacije se mogu prenositi u narednu fiskalnu godinu za financiranje kapitalnih
  projekata iz posebnih fondova, kao i za financiranje kapitalnih projekata od posebnog značaja za razvoj gospodarstva ili
  poboljšanja uspješnosti." Čl. 65: it applies to the fiscal year 2026.
* Budget law čl. 56 st. 1: "Odobrene aproprijacije za fiskalnu godinu mogu se koristiti do 31. siječnja naredne godine."; st. 2
  carry-over "za financiranje kapitalnih projekata iz posebnih fondova"; st. 3 carry-over "za financiranje višegodišnjih kapitalnih
  ulaganja iz usvojenih programa javnih investicija, a koji su iskazani u tabeli pregleda …", if the investment goes on, on the
  user's reasoned request; st. 4 by a decision of the Government. Čl. 2 tač. lll: at least 500.000 KM and three years.
* FBiH budget law čl. 58 st. 1 to 4: the same words; čl. 66 applies čl. 46 to 65 'shodno' to the cantons' budgets; čl. 2 tač. 56
  has the same 500.000 KM and three years for a canton.

**Readings.** 'Mogu se koristiti do 31. siječnja' ends the authority to spend; st. 2 and 3 are the only cases in which it
goes on. Execution law čl. 58 st. 1 has the same rule for listed economic codes and st. 2 is its exception; its st. 3
(multi-year projects) is not needed here. Whether a project is 'od posebnog značaja …' only a body can decide (`znacaj`).

**The two priority clauses.** Execution law čl. 63 st. 1: "U slučaju da drugi zakoni i propisi sadrže odredbe o načinu
izvršavanja Proračuna i pravima i obvezama korisnika proračunskih sredstava, koje su u suprotnosti s ovim Zakonom, primjenjivat
će se odredbe ovog Zakona." Budget law čl. 102: "U slučaju da su odredbe drugih zakona i propisa u suprotnosti s ovim Zakonom,
primjenjivat će se ovaj Zakon." Each law puts itself first, so the clauses point opposite ways (`unsettled`), whatever
*specialis* and *posterior* say.
-/

namespace BihLaw.Findings.Bih1582CrossCheck

open BihLaw

/-- An unused appropriation at the end of a fiscal year. -/
structure Aproprijacija where
  /-- of the canton's own budget, not of a city or municipality -/
  zupanijskiProracun : Bool
  fiskalnaGodina : Nat
  kapitalniProjekt : Bool
  izPosebnogFonda : Bool
  /-- total value of the investment in KM, and its length in years (čl. 2 tač. lll) -/
  vrijednostKM : Nat
  trajanjeGodina : Nat
  /-- in an adopted programme of public investments and in the table of multi-year investments -/
  uProgramuITabeli : Bool
  realizacijaSeNastavlja : Bool
  obrazlozenZahtjev : Bool
  odlukaVladeOPrijenosu : Bool
  deriving Repr, DecidableEq

/-- Whether the appropriation is carried into the next year, for use after 31 January. -/
inductive Postupak where
  | prenosiSe
  | istice
  deriving Repr, DecidableEq

/-- The open term of execution law čl. 58 st. 2. -/
def znacaj : OpenTerm Aproprijacija where
  term := "od posebnog značaja za razvoj gospodarstva ili poboljšanja uspješnosti"
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu"
      gazette := "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26", article := "čl. 58 st. 2" }
  decidedBy := "Vlada Županije Zapadnohercegovačke, odnosno Ministarstvo financija"
  why := "The law gives no measure of a project's special importance."

/-- Budget law čl. 56 st. 3 and 4 with čl. 2 tač. lll (FBiH čl. 58 st. 3 and 4 with čl. 2 tač. 56): a multi-year investment that may
be carried over. -/
def VisegodisnjeUlaganje (s : Aproprijacija) : Prop :=
  500000 ≤ s.vrijednostKM ∧ 3 ≤ s.trajanjeGodina ∧ s.uProgramuITabeli = true ∧ s.realizacijaSeNastavlja = true ∧
    s.obrazlozenZahtjev = true ∧ s.odlukaVladeOPrijenosu = true

/-- A law of the canton other than `act`: what both priority clauses speak of. -/
def DrugiZupanijskiZakon (act : String) (src : Source) : Prop :=
  src.jurisdiction = .canton "Zapadnohercegovački" ∧ src.rank = .law ∧ src.act ≠ act

/-- Execution law čl. 58 st. 2, second case: an appropriation of the canton's 2026 budget for a capital project of special
importance may be carried over. In force 23. 12. 2025 (čl. 65); 14/26 did not touch it. -/
def izvrsavanje : Norm Aproprijacija Postupak where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu"
      gazette := "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26", article := "čl. 58 st. 2" }
  enacted := 20251223
  scope s := s.zupanijskiProracun = true ∧ s.fiskalnaGodina = 2026 ∧ s.kapitalniProjekt = true ∧ znacaj.Holds s
  overrides := DrugiZupanijskiZakon "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu"
  deontic := .permission fun _ c => c = .prenosiSe

/-- Budget law čl. 56 st. 1 with st. 2 to 4: no use after 31 January unless for a capital project from special funds or a
multi-year investment. St. 3 and 4 as written by 41/23 (1. 1. 2024). -/
def proracuni : Norm Aproprijacija Postupak where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o proračunima u Županiji Zapadnohercegovačkoj"
      gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26", article := "čl. 56 st. 1–4" }
  enacted := 20240101
  scope _ := True
  overrides := DrugiZupanijskiZakon "Zakon o proračunima u Županiji Zapadnohercegovačkoj"
  deontic := .duty fun s c =>
    c = .prenosiSe → (s.kapitalniProjekt = true ∧ s.izPosebnogFonda = true) ∨ VisegodisnjeUlaganje s

/-- FBiH budget law čl. 58 st. 1 to 4, applied to the cantons by čl. 66: the same rule. -/
def federalni : Norm Aproprijacija Postupak where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o budžetima u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26"
      article := "čl. 58 st. 1–4, čl. 66" }
  enacted := 20140101
  scope _ := True
  deontic := .duty fun s c =>
    c = .prenosiSe → (s.kapitalniProjekt = true ∧ s.izPosebnogFonda = true) ∨ VisegodisnjeUlaganje s

/-- Each law's clause puts it before the other: no rule settles the pair. -/
theorem unsettled : ¬ Settled izvrsavanje proracuni ∧ ¬ Settled proracuni izvrsavanje :=
  ⟨fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩),
   fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩)⟩

/-- A one-year capital project of 300.000 KM in the canton's 2026 budget, paid from general revenue. -/
def witness : Aproprijacija :=
  ⟨true, 2026, true, false, 300000, 1, false, true, true, false⟩

/-- The unused money for the witness project, once it is held to be of special importance for economic development, may be carried
into 2027 under the execution law; under the budget law it cannot be used after 31 January 2027. -/
theorem conflict (h : Determined [znacaj] witness) : GenuineConflict izvrsavanje proracuni := by
  have hz : znacaj.Holds witness := h _ (List.mem_singleton.2 rfl)
  exact ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, hz⟩, Norm.applies_of_no_exceptions rfl trivial,
    .prenosiSe, rfl, by simp [witness, VisegodisnjeUlaganje]⟩, unsettled⟩

/-- The same collision with the federal law, which is of another legal order. -/
theorem conflict_federalni (h : Determined [znacaj] witness) : GenuineConflict izvrsavanje federalni := by
  have hz : znacaj.Holds witness := h _ (List.mem_singleton.2 rfl)
  exact ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, hz⟩, Norm.applies_of_no_exceptions rfl trivial,
    .prenosiSe, rfl, by simp [witness, VisegodisnjeUlaganje]⟩, unsettled_of_order_ne (by decide) id id⟩

/-- Control: a capital project from special funds may be carried over under both laws. -/
theorem no_collision_poseban_fond (s : Aproprijacija) (hk : s.kapitalniProjekt = true) (hf : s.izPosebnogFonda = true) :
    ¬ Collide izvrsavanje proracuni s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inl ⟨hk, hf⟩

/-- Control: so may a multi-year investment that meets čl. 56 st. 3 and 4. -/
theorem no_collision_visegodisnje (s : Aproprijacija) (hv : VisegodisnjeUlaganje s) : ¬ Collide izvrsavanje proracuni s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inr hv

/-! ## Added after the comparison

The first module has one more exception, which the blind norms above leave out: unused earmarked revenue goes over into the next year's
budget (budget law čl. 46: "Namjenski prihodi i primitci koji nisu iskorišteni u prethodnoj godini prenose se u proračun za tekuću proračunsku
godinu."; FBiH budget law čl. 48, the same). `namjenska` says which appropriations are paid from such revenue. The witness is paid from general
revenue, so the exception does not reach it. -/

/-- Budget law čl. 56 st. 1 to 4 with the exception of čl. 46. -/
def proracuniSCl46 (namjenska : Aproprijacija → Prop) : Norm Aproprijacija Postupak :=
  { proracuni with exceptions := [{ source := { proracuni.source with article := "čl. 46" }, holds := namjenska }] }

/-- FBiH budget law čl. 58 st. 1 to 4 with the exception of čl. 48. -/
def federalniSCl48 (namjenska : Aproprijacija → Prop) : Norm Aproprijacija Postupak :=
  { federalni with exceptions := [{ source := { federalni.source with article := "čl. 48, čl. 66" }, holds := namjenska }] }

/-- The conflict with the exception of čl. 46 written in: the witness project is not paid from earmarked revenue. -/
theorem conflict_uz_cl46 (namjenska : Aproprijacija → Prop) (hn : ¬ namjenska witness) (h : Determined [znacaj] witness) :
    GenuineConflict izvrsavanje (proracuniSCl46 namjenska) := by
  have hz : znacaj.Holds witness := h _ (List.mem_singleton.2 rfl)
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, hz⟩, ⟨trivial, ?_⟩,
    .prenosiSe, rfl, by simp [witness, VisegodisnjeUlaganje]⟩,
    fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩),
    fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by show proracuni.source.act ≠ _; decide⟩, rfl, rfl⟩)⟩
  intro e he
  rw [List.mem_singleton.1 he]
  exact hn

/-- The same with the federal law. -/
theorem conflict_federalni_uz_cl48 (namjenska : Aproprijacija → Prop) (hn : ¬ namjenska witness)
    (h : Determined [znacaj] witness) : GenuineConflict izvrsavanje (federalniSCl48 namjenska) := by
  have hz : znacaj.Holds witness := h _ (List.mem_singleton.2 rfl)
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, hz⟩, ⟨trivial, ?_⟩,
    .prenosiSe, rfl, by simp [witness, VisegodisnjeUlaganje]⟩,
    unsettled_of_order_ne (by show izvrsavanje.source.jurisdiction ≠ federalni.source.jurisdiction; decide) id id⟩
  intro e he
  rw [List.mem_singleton.1 he]
  exact hn

end BihLaw.Findings.Bih1582CrossCheck
