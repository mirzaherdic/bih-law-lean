import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0818, cross-check (MH-1141)

Second formalization, written without reading `BihLaw.Findings.Bih0818` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in
`corpus/canton-zapadnohercegovacki/zakon-o-prostornom-uredjenju/` (čl. 76–81) and
`corpus/fbih/zakon-o-upravnom-postupku/` (čl. 1–3, 82–94, 98, 227).

**The law.**

* Zakon o prostornom uređenju (ŽZH) čl. 81 st. 1: "Ako inspektor utvrdi da se građenje vrši suprotno dokumentima
  prostornog uređenja, protivno odredbama ovog Zakona, pri čemu je investitor nepoznat ili je nepoznato njegovo
  boravište, može donijeti rješenje i bez saslušanja investitora. Inspektor će odgovarajuće rješenje … oglasiti na
  oglasnoj ploči nadležne inspekcije …"; st. 2: "Rok izvršenja mjera … kao i rok za žalbu počinje teći od dana njihovog
  objavljivanja na oglasnoj ploči tijela u kojem je organizirana inspekcija."
* Zakon o upravnom postupku (FBiH) čl. 92: "Ako se radi o osobi ili više osoba koje organu nisu poznate ili koje se ne
  mogu odrediti, dostavljanje pismena će se izvršiti javnim priopćenjem na oglasnoj tabli organa koji je pismeno izdao.
  Smatra se da je dostavljanje pismena izvršeno poslije isteka 15 dana od dana isticanja priopćenja na oglasnoj tabli,
  ako organ koji je pismeno izdao ne odredi duži rok."; čl. 227 st. 2: "Rok za žalbu za svaku osobu … kojima se rješenje
  dostavlja računa se od dana dostavljanja rješenja."

**Why both bind.** ZUP čl. 1 st. 1 binds 'organi uprave kantona, kao i gradske i općinske službe za upravu', so every
urban-planning inspector of čl. 76. Čl. 2 lets only a 'poseban federalni zakon' depart from it, and čl. 1 st. 2 lets a
canton add only rules 'sukladna ovom zakonu'. The cantonal law's own proviso (čl. 80 st. 1: the rules on administrative
procedure apply 'ako odredbama ovog Zakona nije drugačije utvrđeno') cannot give it a power the federal law denies, and
is no clause by which the ZUP yields.

**Readings.**

* Only the unknown investor is under both. For a known investor of unknown residence the ZUP does not use čl. 92 but a
  temporary representative (čl. 85 st. 2) or čl. 94; that case is under the cantonal norm alone.
* 'Ako zakonom nije drugačije određeno' in čl. 227 st. 1 is about the length of the period (here eight days, čl. 80 st. 3
  of the cantonal law), not about its start (st. 2).
* The FBiH Zakon o prostornom planiranju i korištenju zemljišta has the same rule as the canton's (čl. 96 st. 2), but for
  decisions of the federal inspector. It is not a special federal law for decisions under the cantonal law. The case of
  such a law is an exception here (ZUP čl. 2).
* The day of the event is not counted (ZUP čl. 98 st. 2). This shifts both starts alike.
-/

namespace BihLaw.Findings.Bih0818CrossCheck

open BihLaw

/-- What the inspector knows of the investor. -/
inductive Investitor where
  | poznat
  /-- known, but his residence is not -/
  | nepoznatoBoraviste
  /-- unknown to the body, or cannot be determined -/
  | nepoznat
  deriving Repr, DecidableEq

/-- A first-instance decision posted on the notice board. Days are counted from the posting (day 0). -/
structure Situation where
  /-- the decision was made by a cantonal, city or municipal urban-planning inspector (čl. 76; čl. 80 st. 2) -/
  urbanistickiInspektor : Bool
  /-- the building goes on against the planning documents and the law (čl. 81 st. 1) -/
  gradjenjeProtivnoZakonu : Bool
  investitor : Investitor
  /-- posted on the notice board of the body in which the inspection is organized, which issued the decision -/
  oglasenoNaPloci : Bool
  /-- a longer period than 15 days set by the body, in days (ZUP čl. 92) -/
  odredjeniRok : Option Nat
  /-- a special federal law regulates the question otherwise for this administrative field (ZUP čl. 2) -/
  posebanFederalniZakon : Bool
  deriving Repr, DecidableEq

/-- The day delivery by posting is deemed made: after 15 days, or after the longer period the body set (a shorter one
has no effect). -/
def danDostave (s : Situation) : Nat := max 15 (s.odredjeniRok.getD 15)

def srcZpu (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/24, 23/25", article }

def srcZup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- Čl. 81 st. 1–2: an urban-planning inspector finds building against the plan and the law, the investor or his residence
is unknown, the decision is posted: 'rok za žalbu počinje teći od dana … objavljivanja'. The conduct is the day,
counted from the posting, from which the body counts the period of appeal. -/
def zpu81 : Norm Situation Nat :=
  { source := srcZpu "čl. 81 st. 2", enacted := 20240330,
    scope := fun s => s.urbanistickiInspektor = true ∧ s.gradjenjeProtivnoZakonu = true ∧
      (s.investitor = .nepoznat ∨ s.investitor = .nepoznatoBoraviste) ∧ s.oglasenoNaPloci = true,
    deontic := .duty fun _ c => c = 0 }

/-- ZUP čl. 227 st. 2 with čl. 92, for the decisions of an inspector (čl. 1 st. 1): the person is unknown to the body or
cannot be determined, delivery is by posting: the period of appeal is counted from the day of delivery. Exception: a
special federal law (čl. 2). -/
def zup227 : Norm Situation Nat :=
  { source := srcZup "čl. 227 st. 2",
    scope := fun s => s.urbanistickiInspektor = true ∧ s.investitor = .nepoznat ∧ s.oglasenoNaPloci = true,
    exceptions := [{ source := srcZup "čl. 2", holds := fun s => s.posebanFederalniZakon = true }],
    deontic := .duty fun s c => c = danDostave s }

/-- Wherever both govern, whatever longer period the body set, no start of the period honours both. -/
theorem collide_whenever_both {s : Situation} (h₁ : zpu81.applies s) (h₂ : zup227.applies s) :
    Collide zpu81 zup227 s := by
  refine ⟨h₁, h₂, ?_⟩
  intro c h
  have e₁ : c = 0 := h.1
  have e₂ : c = danDostave s := h.2
  simp only [danDostave] at e₂
  omega

/-- The witness: a municipal urban-planning inspector's decision on building against the plan, by an investor nobody can
name, posted on the inspection's notice board, no longer period set. -/
def svjedok : Situation := ⟨true, true, .nepoznat, true, none, false⟩

/-- For `svjedok` the cantonal law starts the period of appeal on the day of posting; under the ZUP the decision is
delivered, and the period starts, only after 15 days. The two laws belong to different legal orders and neither yields:
the ZUP binds cantonal and municipal bodies and lets only a special federal law depart from it. -/
theorem conflict : GenuineConflict zpu81 zup227 := by
  refine ⟨svjedok, collide_whenever_both ?_ ?_, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl, rfl⟩
  · refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
    intro e he
    rw [List.mem_singleton.mp he]
    exact Bool.false_ne_true
  · exact unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)

/-! ## Consequence and controls -/

/-- With the eight days of čl. 80 st. 3 (last day = start + 8), the period counted from the posting ends before the
decision is deemed delivered under the ZUP. -/
theorem istice_prije_dostave (s : Situation) : 0 + 8 < danDostave s := by
  simp only [danDostave]; omega

/-- A known investor of unknown residence is not under čl. 92: no collision with this norm. -/
theorem no_collision_nepoznato_boraviste {s : Situation} (h : s.investitor = .nepoznatoBoraviste) :
    ¬ Collide zpu81 zup227 s := by
  intro hc
  have h' : s.investitor = .nepoznat := hc.2.1.1.2.1
  rw [h] at h'
  cases h'

/-- Were there a special federal law for these decisions, the ZUP would give way (čl. 2). -/
theorem no_collision_posebni_federalni {s : Situation} (h : s.posebanFederalniZakon = true) :
    ¬ Collide zpu81 zup227 s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih0818CrossCheck
