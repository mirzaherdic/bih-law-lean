import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1584, cross-check (MH-1448)

Second formalization, written without reading `BihLaw.Findings.Bih1584` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1448 and the texts in `corpus/`.

**The texts.**

* Execution law for 2026 čl. 26 st. 1: "U slučaju ostvarenja namjenskih donacija i transfera koji nisu planirani u Proračunu,
  realizaciju transfera u cjelokupnom iznosu će izvršiti Ministarstvo financija, u skladu sa utvrđenom namjenom i definiranim
  korisnikom od strane uplatitelja sredstava, povećanjem rashoda u Proračunu za tu namjenu, a po zahtjevu korisnika i priloženom
  potrebnom dokumentacijom." Čl. 43 st. 1: unplanned donations and grants are directed "odlukom nadležnog ministarstva", or, for a
  user without one, by a decision of the Ministry of Finance.
* Budget law čl. 47 st. 2: "Uplaćene i / ili prenesene pomoći, donacije, … mogu se izvršavati do visine uplaćenih, odnosno
  prenesenih sredstava, po odlukama Vlade, a na prijedlog proračunskog korisnika."
* FBiH budget law čl. 49 st. 2: the same words; čl. 66 applies it 'shodno' to the cantons' budgets.

**Readings.**

* The Ministry's duty depends on the payer's purpose and user, the user's request and its documents, and for a donation on the
  line ministry's decision (čl. 43 st. 1). It names no decision of the Government. That is deliberate: st. 4 of the same čl. 26 asks
  for one ("prema odlukama Vlade") for money the budget planned too low, and st. 1 does not for money it did not plan.
* Čl. 47 st. 2 speaks of all donations paid in, planned or not; only the article's title (payment below the plan) is narrower.
* The Government's decision is not in the Ministry's hands, so it is part of the situation. Where it exists, both laws can be
  kept (`no_collision_s_odlukom`); the collision is where the user asked the Ministry and the Government decided nothing.

**The two priority clauses.** Execution law čl. 63 st. 1: "U slučaju da drugi zakoni i propisi sadrže odredbe o načinu
izvršavanja Proračuna i pravima i obvezama korisnika proračunskih sredstava, koje su u suprotnosti s ovim Zakonom, primjenjivat
će se odredbe ovog Zakona." Budget law čl. 102: "U slučaju da su odredbe drugih zakona i propisa u suprotnosti s ovim Zakonom,
primjenjivat će se ovaj Zakon." Each law puts itself first, so the clauses point opposite ways (`unsettled`), whatever
*specialis* and *posterior* say.
-/

namespace BihLaw.Findings.Bih1584CrossCheck

open BihLaw

/-- Money paid in for a named purpose, and what has been done about it. -/
inductive Vrsta where
  | donacija
  | transferZaPosebneNamjene
  deriving Repr, DecidableEq

structure Situation where
  zupanijskiProracun : Bool
  fiskalnaGodina : Nat
  vrsta : Vrsta
  planiranoUProracunu : Bool
  /-- the amount paid in to the treasury account, KM -/
  uplaceno : Nat
  /-- the payer set the purpose and the user -/
  namjenaIKorisnikOdredeni : Bool
  zahtjevSDokumentacijom : Bool
  /-- čl. 43 st. 1: decision of the line ministry (or of the Ministry of Finance) that directs the donation -/
  odlukaMinistarstva : Bool
  /-- a decision of the Government on the user's proposal -/
  odlukaVlade : Bool
  deriving Repr, DecidableEq

/-- A law of the canton other than `act`: what both priority clauses speak of. -/
def DrugiZupanijskiZakon (act : String) (src : Source) : Prop :=
  src.jurisdiction = .canton "Zapadnohercegovački" ∧ src.rank = .law ∧ src.act ≠ act

/-- Execution law čl. 26 st. 1 with čl. 43 st. 1: the Ministry carries out the whole amount. The conduct is the amount in KM the
Ministry spends. -/
def izvrsavanje : Norm Situation Nat where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu"
      gazette := "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26", article := "čl. 26 st. 1, čl. 43 st. 1" }
  enacted := 20251223
  scope s := s.zupanijskiProracun = true ∧ s.fiskalnaGodina = 2026 ∧ s.planiranoUProracunu = false ∧ 0 < s.uplaceno ∧
    s.namjenaIKorisnikOdredeni = true ∧ s.zahtjevSDokumentacijom = true ∧
    (s.vrsta = .donacija → s.odlukaMinistarstva = true)
  overrides := DrugiZupanijskiZakon "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu"
  deontic := .duty fun s c => c = s.uplaceno

/-- Budget law čl. 47 st. 2: spending only by a decision of the Government on the user's proposal, up to the amount paid in. The
paragraph was written by 41/23 (1. 1. 2024). -/
def proracuni : Norm Situation Nat where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o proračunima u Županiji Zapadnohercegovačkoj"
      gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26", article := "čl. 47 st. 2" }
  enacted := 20240101
  scope s := 0 < s.uplaceno
  overrides := DrugiZupanijskiZakon "Zakon o proračunima u Županiji Zapadnohercegovačkoj"
  deontic := .duty fun s c => c ≤ s.uplaceno ∧ (0 < c → s.odlukaVlade = true)

/-- FBiH budget law čl. 49 st. 2, applied to the cantons by čl. 66: the same rule. -/
def federalni : Norm Situation Nat where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o budžetima u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26"
      article := "čl. 49 st. 2, čl. 66" }
  enacted := 20140101
  scope s := 0 < s.uplaceno
  deontic := .duty fun s c => c ≤ s.uplaceno ∧ (0 < c → s.odlukaVlade = true)

/-- Each law's clause puts it before the other: no rule settles the pair. -/
theorem unsettled : ¬ Settled izvrsavanje proracuni ∧ ¬ Settled proracuni izvrsavanje :=
  ⟨fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩),
   fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩)⟩

/-- A donation of 20.000 KM the 2026 budget did not plan; purpose and user set by the donor, the line ministry's decision taken, the
user's request with its documents before the Ministry of Finance, no decision of the Government. -/
def witness : Situation := ⟨true, 2026, .donacija, false, 20000, true, true, true, false⟩

/-- The execution law tells the Ministry to spend the witness donation in full; the budget law lets it spend nothing before the
Government decides. -/
theorem conflict : GenuineConflict izvrsavanje proracuni := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [izvrsavanje, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [proracuni, witness]), ?_⟩, unsettled⟩
  intro c ⟨h1, _, h2⟩
  have hc : c = 20000 := h1
  subst hc
  exact absurd (h2 (by decide)) (by decide)

/-- The same collision with the federal law. -/
theorem conflict_federalni : GenuineConflict izvrsavanje federalni := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [izvrsavanje, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [federalni, witness]), ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  intro c ⟨h1, _, h2⟩
  have hc : c = 20000 := h1
  subst hc
  exact absurd (h2 (by decide)) (by decide)

/-- Control: with a decision of the Government the Ministry keeps both laws by spending the whole amount. -/
theorem no_collision_s_odlukom (s : Situation) (h : s.odlukaVlade = true) : ¬ Collide izvrsavanje proracuni s :=
  fun ⟨_, _, hn⟩ => hn s.uplaceno ⟨rfl, Nat.le_refl _, fun _ => h⟩

end BihLaw.Findings.Bih1584CrossCheck
