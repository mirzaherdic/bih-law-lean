import BihLaw.Defeasible

/-!
# BIH-1245, cross-check (MH-1260)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o prosvjetnoj inspekciji (Narodne novine Hercegbosanske županije
9/14, 10/26), čl. 1–10, 14–17, 23–31; Zakon o upravnom postupku (2/98, 48/99, 61/22), čl. 1–4, 36, 206–213, 299; Zakon o
inspekcijama Federacije Bosne i Hercegovine (73/14, 19/17), čl. 1–6, 117, 121–125, 168. The cross-check module of the
sister finding of another canton (BIH-1189) was read before writing.

**Claim.** After an oral decision in an urgent case the inspector may leave it unwritten until a party asks, and then
has fifteen days (cantonal čl. 29 st. 4); the ZUP requires a written decision within eight days of the oral one (čl. 212).

## Readings

* *Cantonal čl. 29 st. 4 as a permission.* The written decision follows 'na zahtjev stranke', within fifteen days of a
  request that may come up to 60 days after the oral decision. So the inspector need not write one unasked, and after a
  request of day 60 may write it on day 75. Čl. 25 st. 2 confirms it is a rule and no gap: it takes 'članak 29.' out of
  the ordinary 30-day limit.
* *Cantonal čl. 28 st. 4* has a decision that denies the appeal suspensive effect served within three days of the closing
  of the record. Čl. 25 st. 2 names it beside čl. 29, as a separate case, so it is read as not reaching oral decisions.
  If it does reach them the permission is narrower, but the record may close days after the oral decision, and the
  conflict stays (`conflict_clan_28`).
* *Cantonal čl. 4 st. 7* applies the ZUP 'u svim pitanjima koja nisu drugačije propisana ovim Zakonom'. By it the
  cantonal norm does not yield. Nor does the ZUP: cantonal rules of procedure must accord with it (čl. 1 st. 2) and only
  a special federal law may depart from it (čl. 2).
* *Urgency and danger* are for the inspector to establish, in both laws in nearly the same words. The situation is one in
  which the inspector *has* issued the oral decision on such a ground; what is left is what must follow.
* *ZUP čl. 211 st. 2* (written only on request) is for minor matters that grant a party's request, not orders and bans.
* *Zakon o inspekcijama čl. 124* asks for the written decision within three days. If it governs this inspection, a
  decision in time under it is also in time under čl. 212 (`rok_tri_dana`).
-/

namespace BihLaw.Findings.Bih1245CrossCheck

def zpi (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o prosvjetnoj inspekciji",
    gazette := "Narodne novine Hercegbosanske županije 9/14, 10/26", article }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- The ground on which the inspector issued the oral decision. -/
inductive Razlog where
  /-- 'Javni mir i sigurnost', named by both laws. -/
  | mirISigurnost
  /-- 'Javni red' alone, named by the cantonal law only. -/
  | samoJavniRed
  /-- Immediate danger to people's life and health. -/
  | opasnostZaLjude
  /-- Immediate danger to property. -/
  | opasnostZaImovinu
  | drugi
  deriving DecidableEq, Repr

/-- An oral decision and what followed it. Calendar days, counted from the oral decision (day 0). -/
structure UsmenoRjesenje where
  /-- Issued by an education inspector of Kanton 10 in supervision (cantonal čl. 3, 4). -/
  prosvjetniInspektorK10 : Bool
  /-- An order or ban of cantonal čl. 29 st. 1. -/
  mjeraIzStava1 : Bool
  /-- Issued as a measure in an exceptionally urgent case. -/
  iznimnoHitno : Bool
  razlog : Razlog
  /-- It orders execution without delay (ZUP čl. 212), an appeal not suspending it (cantonal čl. 28 st. 4). -/
  odmahIzvrsno : Bool
  /-- The day the record of the supervision is closed. -/
  zapisnikZakljucen : Nat
  /-- The day of a party's request for the written decision, if any. -/
  zahtjev : Option Nat
  /-- A special federal law regulates the matter otherwise (ZUP čl. 2). -/
  posebniFederalniZakon : Bool

/-- The day the written decision is issued; `none`: never. -/
abbrev Pismeno := Option Nat

/-- What čl. 29 st. 4 leaves open to the inspector: anything while no request came by day 60; after one, any day up to
fifteen days later. -/
def dopusteno (s : UsmenoRjesenje) (c : Pismeno) : Prop :=
  match s.zahtjev with
  | none => True
  | some r => 60 < r ∨ ∃ d, c = some d ∧ d ≤ r + 15

/-- Cantonal čl. 29 st. 4: "Na zahtjev stranke usmeno će se rješenje izdati u pisanome obliku u roku od petnaest (15) dana
od dana podnošenja zahtjeva. Taj se zahtjev može podnijeti u roku od 60 dana od dana donošenja usmenoga rješenja."
Conditions from st. 3: "U iznimno žurnim slučajevima, kad se radi o poduzimanju mjera radi osiguranja javnog reda, mira i
sigurnosti ili radi otklanjanja neposredne opasnosti za život i zdravlje ljudi ili za imovinu, rješenje iz stavka (1)
ovoga članka može se donijeti i usmeno." -/
def naZahtjev : Norm UsmenoRjesenje Pismeno :=
  { source := zpi "čl. 29 st. 4",
    scope := fun s => s.prosvjetniInspektorK10 = true ∧ s.mjeraIzStava1 = true ∧ s.iznimnoHitno = true ∧
      s.razlog ≠ .drugi,
    deontic := .permission dopusteno }

/-- ZUP čl. 2: "Pojedina pitanja postupka za određenu upravnu oblast mogu se samo izuzetno, posebnim federalnim zakonom,
urediti drukčije nego što su uređena ovim zakonom …" -/
def posebniZakon : Exception UsmenoRjesenje :=
  { source := zup "čl. 2", holds := fun s => s.posebniFederalniZakon = true }

/-- ZUP čl. 212: "Kad je riječ o poduzimanju iznimno hitnih mjera u cilju osiguranja javnog mira i sigurnosti ili radi
otklanjanja neposredne opasnosti po život i zdravlje ljudi ili imovine, nadležni organ, odnosno ovlaštena službena osoba
nadležnog organa (član 36.), može donijeti rješenje i usmeno i narediti njegovo izvršenje bez odgađanja, s tim što je
dužan donijeti pismeno rješenje najkasnije u roku od osam dana od dana donošenja usmenog rješenja." It binds cantonal
administrative bodies (čl. 1 st. 1). 'Odmah izvršno' is kept as a condition, the narrower reading. -/
def osamDana : Norm UsmenoRjesenje Pismeno :=
  { source := zup "čl. 212",
    scope := fun s => s.prosvjetniInspektorK10 = true ∧ s.iznimnoHitno = true ∧ s.odmahIzvrsno = true ∧
      s.razlog ≠ .samoJavniRed ∧ s.razlog ≠ .drugi,
    exceptions := [posebniZakon],
    deontic := .duty fun _ c => ∃ d, c = some d ∧ d ≤ 8 }

/-- The inspector orally bans teaching in a school building that threatens to collapse, with immediate effect. The record
is closed on day 6. Nobody asks for a written decision. -/
def witness : UsmenoRjesenje :=
  { prosvjetniInspektorK10 := true, mjeraIzStava1 := true, iznimnoHitno := true, razlog := .opasnostZaLjude,
    odmahIzvrsno := true, zapisnikZakljucen := 6, zahtjev := none, posebniFederalniZakon := false }

theorem unsettled : ¬ Settled naZahtjev osamDana ∧ ¬ Settled osamDana naZahtjev :=
  unsettled_of_order_ne (by simp [naZahtjev, osamDana, zpi, zup]) (fun h => h) (fun h => h)

/-- In `witness` the ban is a measure of čl. 29 st. 1 (tač. a, d) taken for an immediate danger to life, the ground of both
articles. The cantonal law lets the inspector write nothing, as nobody asked; the ZUP requires it by day 8. -/
theorem conflict : GenuineConflict naZahtjev osamDana := by
  refine ⟨witness, ⟨⟨by simp [naZahtjev, witness], by simp [naZahtjev]⟩,
    ⟨by simp [osamDana, witness], by simp [osamDana, posebniZakon, witness]⟩, none, ?_, ?_⟩, unsettled⟩
  · simp [dopusteno, witness]
  · intro ⟨d, h, _⟩
    cases h

/-- With a request on day 60 the cantonal law allows the written decision on day 75. -/
theorem conflict_na_zahtjev :
    GenuineConflictAt naZahtjev osamDana { witness with zahtjev := some 60 } := by
  refine ⟨⟨⟨by simp [naZahtjev, witness], by simp [naZahtjev]⟩,
    ⟨by simp [osamDana, witness], by simp [osamDana, posebniZakon, witness]⟩, some 75, ?_, ?_⟩, unsettled⟩
  · exact Or.inr ⟨75, rfl, by decide⟩
  · intro ⟨d, h, hd⟩
    cases h
    omega

/-- The permission if čl. 28 st. 4 reaches oral decisions too: "Takvo se rješenje dostavlja u roku od tri (3) dana od dana
zaključenja zapisnika." -/
def naZahtjevUzClan28 : Norm UsmenoRjesenje Pismeno :=
  { naZahtjev with
    deontic := .permission fun s c => dopusteno s c ∧
      (s.odmahIzvrsno = true → ∃ d, c = some d ∧ d ≤ s.zapisnikZakljucen + 3) }

/-- Even then: the record is closed on day 6, so the written decision may come on day 9. -/
theorem conflict_clan_28 : GenuineConflict naZahtjevUzClan28 osamDana := by
  refine ⟨witness, ⟨⟨by simp [naZahtjevUzClan28, naZahtjev, witness], by simp [naZahtjevUzClan28, naZahtjev]⟩,
    ⟨by simp [osamDana, witness], by simp [osamDana, posebniZakon, witness]⟩, some 9, ?_, ?_⟩,
    unsettled_of_order_ne (by simp [naZahtjevUzClan28, naZahtjev, osamDana, zpi, zup]) (fun h => h) (fun h => h)⟩
  · exact ⟨by simp [dopusteno, witness], fun _ => ⟨9, rfl, by decide⟩⟩
  · intro ⟨d, h, hd⟩
    cases h
    omega

/-- The three days of Zakon o inspekcijama čl. 124 lie within the eight of ZUP čl. 212. -/
theorem rok_tri_dana (c : Pismeno) (h : ∃ d, c = some d ∧ d ≤ 3) : ∃ d, c = some d ∧ d ≤ 8 := by
  obtain ⟨d, hc, hd⟩ := h
  exact ⟨d, hc, by omega⟩

end BihLaw.Findings.Bih1245CrossCheck
