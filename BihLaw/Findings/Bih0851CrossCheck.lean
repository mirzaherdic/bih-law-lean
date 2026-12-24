import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0851, cross-check (MH-1156)

Second formalization, written without reading `BihLaw.Findings.Bih0851` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-sarajevo/zakon-o-prostornom-uredjenju-kantona-sarajevo/` (čl. 145–158, 176) and
`corpus/fbih/zakon-o-upravnom-postupku/` (čl. 1–3, 54, 82–98, 227).

**The law.**

* Zakon o prostornom uređenju Kantona Sarajevo čl. 157 st. 1: "Ako inspektor utvrdi da se građenje vrši suprotno planskom
  dokumentu, protivno odredbama ovog zakona, pri čemu je investitor nepoznat ili je nepoznato njegovo boravište, može
  donijeti rješenje i bez saslušanja investitora. Inspektor će odgovarajuće rješenje i zaključak o dozvoli izvršenja
  oglasiti na oglasnoj ploči nadležne inspekcije, a isto postaviti na građevini koja se gradi ili objektu kontrole.";
  st. 2: "Rok izvršenja mjera … kao i rok za žalbu počinje teći od dana njihovog objavljivanja na oglasnoj ploči organa u
  kojem je organizovana inspekcija."
* Zakon o upravnom postupku (FBiH) čl. 92: "Ako se radi o osobi ili više osoba koje organu nisu poznate ili koje se ne
  mogu odrediti, dostavljanje pismena će se izvršiti javnim priopćenjem na oglasnoj tabli organa koji je pismeno izdao.
  Smatra se da je dostavljanje pismena izvršeno poslije isteka 15 dana od dana isticanja priopćenja na oglasnoj tabli,
  ako organ koji je pismeno izdao ne odredi duži rok."; čl. 227 st. 2: "Rok za žalbu za svaku osobu i za svaki organ
  kojima se rješenje dostavlja računa se od dana dostavljanja rješenja."

**Why both bind.** ZUP čl. 1 st. 1 binds 'organi uprave kantona, kao i gradske i općinske službe za upravu', so the
cantonal, city and municipal inspectors of čl. 145 of the cantonal law. Čl. 2 lets only a 'poseban federalni zakon' depart
from it; a canton may add only rules 'sukladna ovom zakonu' (čl. 1 st. 2). The cantonal law applies the rules on
administrative procedure 'ukoliko ovim zakonom nije drugačije utvrđeno' (čl. 176): that clause claims priority for the
cantonal law, it does not make it yield.

**Readings.**

* Only the investor unknown to the body is under both. For a known investor of unknown residence the ZUP provides a
  temporary representative (čl. 85 st. 2, čl. 54), or čl. 94 when he moved during the procedure, not čl. 92.
* 'Ako zakonom nije drugačije određeno' stands in čl. 227 st. 1, on the length of the period, not in st. 2, on its start.
  The cantonal law sets no other length for these decisions, so it is 15 days.
* The duty of the ZUP is stated as a floor: the start is not before the 15th day after posting (or the end of the longer
  period). Whether 'poslije isteka' means that day or the next does not matter.
* The day of the event is not counted (ZUP čl. 98 st. 2); this shifts both starts alike.
* The federal law on spatial planning has the canton's rule for decisions of the *federal* building inspector only
  (čl. 96); it is not a special federal law for the inspectors of the canton.
-/

namespace BihLaw.Findings.Bih0851CrossCheck

open BihLaw

/-- What the inspector knows of the investor. -/
inductive Investitor where
  | poznat
  | nepoznatoBoraviste
  /-- 'nepoznat'; ZUP: 'organu nisu poznate ili … se ne mogu odrediti' -/
  | nepoznat
  deriving Repr, DecidableEq

structure Situation where
  /-- a first-instance decision (rješenje) of a cantonal, city or municipal urban-planning and building inspector of
  Kanton Sarajevo, open to appeal (čl. 145 st. 1, čl. 158 st. 1) -/
  rjesenjeInspektora : Bool
  /-- building goes on against the planning document and the law (čl. 157 st. 1) -/
  gradjenjeProtivnoZakonu : Bool
  investitor : Investitor
  /-- posted on the notice board of the inspection, the body that issued the decision -/
  oglasenoNaPloci : Bool
  /-- a longer period set by the body, in days from the posting (ZUP čl. 92) -/
  duziRok : Option Nat
  /-- a special federal law regulates this question otherwise (ZUP čl. 2) -/
  posebanFederalniZakon : Bool
  deriving Repr, DecidableEq

/-- Days that must run from the posting before delivery is deemed made: 15, or the longer period the body set. -/
def istekRoka (s : Situation) : Nat := max 15 (s.duziRok.getD 15)

def srcZpu (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o prostornom uređenju Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 24/17, 1/18", article }

def srcZup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- Čl. 157 st. 1–2: building against the plan and the law, investor unknown or of unknown residence, decision posted:
'rok za žalbu počinje teći od dana njihovog objavljivanja na oglasnoj ploči'. The conduct is the day, counted from the
posting (day 0), from which the body counts the period of appeal. -/
def zpu157 : Norm Situation Nat :=
  { source := srcZpu "čl. 157 st. 2",
    scope := fun s => s.rjesenjeInspektora = true ∧ s.gradjenjeProtivnoZakonu = true ∧
      (s.investitor = .nepoznat ∨ s.investitor = .nepoznatoBoraviste) ∧ s.oglasenoNaPloci = true,
    deontic := .duty fun _ c => c = 0 }

/-- ZUP čl. 227 st. 2 with čl. 92, for an inspector's decision (čl. 1 st. 1) addressed to a person unknown to the body and
posted on its board: the period of appeal is counted from delivery, deemed made 'poslije isteka 15 dana' or the longer
period. Exception: a special federal law (čl. 2). -/
def zup227 : Norm Situation Nat :=
  { source := srcZup "čl. 227 st. 2",
    scope := fun s => s.rjesenjeInspektora = true ∧ s.investitor = .nepoznat ∧ s.oglasenoNaPloci = true,
    exceptions := [{ source := srcZup "čl. 2", holds := fun s => s.posebanFederalniZakon = true }],
    deontic := .duty fun s c => istekRoka s ≤ c }

/-- Wherever both govern, whatever longer period the body set, no start of the period honours both. -/
theorem collide_whenever_both {s : Situation} (h₁ : zpu157.applies s) (h₂ : zup227.applies s) :
    Collide zpu157 zup227 s := by
  refine ⟨h₁, h₂, ?_⟩
  intro c h
  have e₁ : c = 0 := h.1
  have e₂ : istekRoka s ≤ c := h.2
  simp only [istekRoka] at e₂
  omega

/-- A municipal inspector's decision on building against the plan by an investor nobody can name, posted on the
inspection's board, no longer period set, no special federal law. -/
def svjedok : Situation := ⟨true, true, .nepoznat, true, none, false⟩

/-- For `svjedok` the cantonal law starts the period of appeal on the day of posting; under the ZUP the decision is
delivered, and the period starts, only once 15 days have run. The laws belong to different legal orders and neither
yields to the other. -/
theorem conflict : GenuineConflict zpu157 zup227 := by
  refine ⟨svjedok, collide_whenever_both ?_ ?_, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl, rfl⟩
  · refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
    intro e he
    rw [List.mem_singleton.mp he]
    exact Bool.false_ne_true
  · exact unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-! ## Consequence and controls -/

/-- With the 15 days of ZUP čl. 227 st. 1 the period counted from the posting has run out no later than the first day from
which the ZUP lets it be counted. -/
theorem istice_prije_pocetka (s : Situation) : 0 + 15 ≤ istekRoka s := by
  simp only [istekRoka]; omega

/-- A known investor of unknown residence is not under čl. 92: no collision with this norm. -/
theorem no_collision_nepoznato_boraviste {s : Situation} (h : s.investitor = .nepoznatoBoraviste) :
    ¬ Collide zpu157 zup227 s := by
  intro hc
  have h' : s.investitor = .nepoznat := hc.2.1.1.2.1
  rw [h] at h'
  cases h'

/-- Were there a special federal law for these decisions, the ZUP would give way (čl. 2). -/
theorem no_collision_posebni_federalni {s : Situation} (h : s.posebanFederalniZakon = true) :
    ¬ Collide zpu157 zup227 s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih0851CrossCheck
