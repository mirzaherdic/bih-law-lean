import BihLaw.Defeasible

/-!
# BIH-1189, cross-check (MH-1241)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o prosvjetnoj inspekciji (Narodne novine Županije
Zapadnohercegovačke 7/14), read whole; Zakon o upravnom postupku (Službene novine Federacije BiH 2/98, 48/99, 61/22),
čl. 1–5, 139, 200–213, 299; Zakon o inspekcijama Federacije Bosne i Hercegovine (Službene novine Federacije BiH 73/14,
19/17), čl. 1–6, 117–125, 168.

**Claim.** After an oral decision in an urgent case, the inspector may leave it without a written one unless a party
asks (cantonal čl. 29 st. 4); the ZUP requires a written one within eight days of the oral one (čl. 212).

## Readings

* *Cantonal čl. 29 st. 4 as a permission.* The written decision is issued 'na zahtjev stranke', within eight days of a
  request that may come within 60 days of the oral decision. The act so leaves the inspector free not to issue one
  without a request, and to issue it up to day 68. That this is no gap: čl. 25 st. 2 takes the cases of čl. 29 out of
  the eight-day limit for serving decisions, and čl. 29 st. 3 asks only that the oral decision enter the record.
* *Cantonal čl. 4 st. 8* applies the ZUP 'u svim pitanjima koja nisu drugačije propisana ovim zakonom'. It gives
  priority to the cantonal law, so no norm here yields to the ZUP by it; nor may the canton claim that priority: its
  supplementary rules must accord with the ZUP (ZUP čl. 1 st. 2), and only a special federal law may depart from it
  (čl. 2). Neither clause makes the cantonal norm yield in its own words; they show it is unlawful.
* *Urgency.* Both articles leave it to the body that decides. The situation is one where the inspector *has* so decided
  and issued the oral decision on that ground; what is left is what must follow.
* *ZUP čl. 211 st. 2* (a written decision only on request) concerns minor matters in which a party's request is
  granted, never an order or ban.
* *Zakon o inspekcijama čl. 124* asks for the written decision within three days. If it governs the cantonal education
  inspection, it tightens čl. 212 and does not relax it (`rok_tri_dana`), and collides with the permission too.
-/

namespace BihLaw.Findings.Bih1189CrossCheck

def zpi (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o prosvjetnoj inspekciji",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/14", article }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- The ground on which the oral decision was issued. -/
inductive Razlog where
  /-- 'Radi osiguranja javnog reda, mira i sigurnosti' / 'u cilju osiguranja javnog mira i sigurnosti'. -/
  | javniMirISigurnost
  /-- Immediate danger to the life and health of people. -/
  | opasnostZaLjude
  /-- Immediate danger to property. -/
  | opasnostZaImovinu
  | drugi
  deriving DecidableEq, Repr

/-- An oral decision and what followed. Days are calendar days, counted from the oral decision (day 0). -/
structure UsmenoRjesenje where
  /-- Issued by the education inspector of the Županija in inspection supervision (cantonal čl. 3, 4). -/
  prosvjetniInspektorZZH : Bool
  /-- It orders or bans something listed in cantonal čl. 29 st. 1. -/
  mjeraIzStava1 : Bool
  /-- It was issued as a measure in an exceptionally urgent case ('iznimno žurni slučajevi', 'iznimno hitne mjere'). -/
  iznimnoHitno : Bool
  razlog : Razlog
  /-- The day of the first request of a party for the written decision, if any. -/
  zahtjev : Option Nat
  /-- A special federal law regulates the matter otherwise (ZUP čl. 2). -/
  posebniFederalniZakonDrukcije : Bool

/-- The day the written decision is issued; `none`: it never is. -/
abbrev Pismeno := Option Nat

/-- Cantonal čl. 29 st. 4: "Na zahtjev stranke usmeno će se rješenje izdati u pisanome obliku u roku od osam dana od
dana podnošenja zahtjeva. Taj se zahtjev može podnijeti u roku od 60 dana od dana donošenja usmenoga rješenja."
Conditions (st. 3): "U iznimno žurnim slučajevima, kad se radi o poduzimanju mjera radi osiguranja javnog reda, mira i
sigurnosti ili radi otklanjanja neposredne opasnosti za život i zdravlje ljudi ili za imovinu, rješenje iz stavka (1)
ovoga članka može se donijeti i usmeno."
Allowed: no written decision unless a request came by day 60; after such a request, any day up to eight days later. -/
def samoNaZahtjev : Norm UsmenoRjesenje Pismeno :=
  { source := zpi "čl. 29 st. 4",
    scope := fun s => s.prosvjetniInspektorZZH = true ∧ s.mjeraIzStava1 = true ∧ s.iznimnoHitno = true ∧
      s.razlog ≠ .drugi,
    deontic := .permission fun s c =>
      match s.zahtjev with
      | none => True
      | some r => 60 < r ∨ ∃ d, c = some d ∧ d ≤ r + 8 }

/-- ZUP čl. 2: "Pojedina pitanja postupka za određenu upravnu oblast mogu se samo izuzetno, posebnim federalnim zakonom,
urediti drukčije …" -/
def posebniZakon : Exception UsmenoRjesenje :=
  { source := zup "čl. 2", holds := fun s => s.posebniFederalniZakonDrukcije = true }

/-- ZUP čl. 212: "Kad je riječ o poduzimanju iznimno hitnih mjera u cilju osiguranja javnog mira i sigurnosti ili radi
otklanjanja neposredne opasnosti po život i zdravlje ljudi ili imovine, nadležni organ, odnosno ovlaštena službena
osoba nadležnog organa (član 36.), može donijeti rješenje i usmeno …, s tim što je dužan donijeti pismeno rješenje
najkasnije u roku od osam dana od dana donošenja usmenog rješenja." It binds the cantons' administrative bodies (čl. 1
st. 1), the inspector of the cantonal Ministry among them. -/
def uRokuOsamDana : Norm UsmenoRjesenje Pismeno :=
  { source := zup "čl. 212",
    scope := fun s => s.prosvjetniInspektorZZH = true ∧ s.iznimnoHitno = true ∧ s.razlog ≠ .drugi,
    exceptions := [posebniZakon],
    deontic := .duty fun _ c => ∃ d, c = some d ∧ d ≤ 8 }

/-- The inspector orally bans teaching in a school building because of an immediate danger to the pupils' lives
(cantonal čl. 29 st. 1 tač. a, st. 3). Nobody asks for a written decision. -/
def witness : UsmenoRjesenje :=
  { prosvjetniInspektorZZH := true, mjeraIzStava1 := true, iznimnoHitno := true, razlog := .opasnostZaLjude,
    zahtjev := none, posebniFederalniZakonDrukcije := false }

theorem unsettled : ¬ Settled samoNaZahtjev uRokuOsamDana ∧ ¬ Settled uRokuOsamDana samoNaZahtjev :=
  unsettled_of_order_ne (by simp [samoNaZahtjev, uRokuOsamDana, zpi, zup]) (fun h => h) (fun h => h)

/-- In `witness` the oral ban meets the conditions of both articles, which name the same grounds. The cantonal law lets
the inspector issue no written decision; the ZUP forbids that. -/
theorem conflict : GenuineConflict samoNaZahtjev uRokuOsamDana := by
  refine ⟨witness, ⟨⟨by simp [samoNaZahtjev, witness], by simp [samoNaZahtjev]⟩,
    ⟨by simp [uRokuOsamDana, witness], by simp [uRokuOsamDana, posebniZakon, witness]⟩, none, ?_, ?_⟩, unsettled⟩
  · simp [witness]
  · intro ⟨d, h, _⟩
    cases h

/-- Also where a party asks: on a request of day 60 the cantonal law allows the written decision on day 68. -/
theorem conflict_na_zahtjev :
    GenuineConflictAt samoNaZahtjev uRokuOsamDana { witness with zahtjev := some 60 } := by
  refine ⟨⟨⟨by simp [samoNaZahtjev, witness], by simp [samoNaZahtjev]⟩,
    ⟨by simp [uRokuOsamDana, witness], by simp [uRokuOsamDana, posebniZakon, witness]⟩, some 68, ?_, ?_⟩, unsettled⟩
  · exact Or.inr ⟨68, rfl, by decide⟩
  · intro ⟨d, h, hd⟩
    cases h
    omega

/-- The three days of Zakon o inspekcijama čl. 124 lie within the eight of ZUP čl. 212. -/
theorem rok_tri_dana (c : Pismeno) (h : ∃ d, c = some d ∧ d ≤ 3) : ∃ d, c = some d ∧ d ≤ 8 := by
  obtain ⟨d, hc, hd⟩ := h
  exact ⟨d, hc, by omega⟩

end BihLaw.Findings.Bih1189CrossCheck
