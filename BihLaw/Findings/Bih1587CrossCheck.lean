import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1587, cross-check (MH-1448)

Second formalization, written without reading `BihLaw.Findings.Bih1587` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1448 and the texts in `corpus/`.

**The texts.**

* Budget law čl. 58 st. 1 (as replaced by 8/26, in force 17. 4. 2026): "Sredstva tekuće zalihe, planirana u proračunu, koriste se za
  nepredviđene namjene, za koje u proračunu nisu planirana sredstva ili za namjene za koje se tijekom godine pokaže da za njih nisu
  utvrđena dovoljna sredstva, jer ih pri planiranju proračuna nije bilo moguće predvidjeti te u drugim slučajevima kada o tome
  odluči Vlada." St. 4: "Sredstva tekuće zalihe ne mogu se koristiti za pozajmljivanje."
* Execution law for 2026 čl. 15 st. 2: "Iz tekuće zalihe podmiruju se hitni i nepredviđeni izdaci koji se pojave u tijeku proračunske
  godine." Čl. 16 st. 1: the costs of more staff, wider competence or a new user are also met from the reserve, with the
  Government's approval.

**Readings.**

* Čl. 15 st. 2 says what the reserve is for. Budget money is spent only for its purpose (budget law čl. 6 st. 4), so the sentence
  limits: the three conditions ('hitni', 'nepredviđeni', arising in the year) are joined by 'i'. Čl. 16 st. 1 is an exception.
* Čl. 15 st. 1 ("O korištenju sredstava tekuće zalihe odlučuje Vlada") says who decides, not that the Government may leave st. 2.
* 'Hitni' is a term a body decides. The conflict does not rest on it: the witness expense was foreseen, so it is outside čl. 15
  st. 2 whether or not it is urgent (`conflict_ma_koliko_hitno`).

**The two priority clauses.** Execution law čl. 63 st. 1: "U slučaju da drugi zakoni i propisi sadrže odredbe o načinu
izvršavanja Proračuna i pravima i obvezama korisnika proračunskih sredstava, koje su u suprotnosti s ovim Zakonom, primjenjivat
će se odredbe ovog Zakona." Budget law čl. 102: "U slučaju da su odredbe drugih zakona i propisa u suprotnosti s ovim Zakonom,
primjenjivat će se ovaj Zakon." Each law puts itself first, so the clauses point opposite ways (`unsettled`), whatever
*specialis* and *posterior* say. Here *posterior* points to the budget law (8/26) and *specialis* to the execution law.
-/

namespace BihLaw.Findings.Bih1587CrossCheck

open BihLaw

/-- An expense proposed for payment from the reserve. -/
structure Izdatak where
  zupanijskiProracun : Bool
  /-- the day of payment, `YYYYMMDD` -/
  dan : Nat
  hitan : Bool
  nepredviden : Bool
  pojavioSeUTijekuGodine : Bool
  /-- execution law čl. 16 st. 1: more staff, wider competence or a new user under a regulation -/
  povecanjeNadleznosti : Bool
  odlukaVlade : Bool
  pozajmica : Bool
  deriving Repr, DecidableEq

/-- Whether the reserve pays. -/
inductive Postupak where
  | placaSeIzZalihe
  | nePlacaSeIzZalihe
  deriving Repr, DecidableEq

/-- A law of the canton other than `act`: what both priority clauses speak of. -/
def DrugiZupanijskiZakon (act : String) (src : Source) : Prop :=
  src.jurisdiction = .canton "Zapadnohercegovački" ∧ src.rank = .law ∧ src.act ≠ act

/-- Budget law čl. 58 st. 1, last case, with st. 4: any other case the Government decides, except lending. -/
def proracuni : Norm Izdatak Postupak where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o proračunima u Županiji Zapadnohercegovačkoj"
      gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26", article := "čl. 58 st. 1, 4" }
  enacted := 20260417
  scope s := 20260417 ≤ s.dan ∧ s.odlukaVlade = true ∧ s.pozajmica = false
  overrides := DrugiZupanijskiZakon "Zakon o proračunima u Županiji Zapadnohercegovačkoj"
  deontic := .permission fun _ c => c = .placaSeIzZalihe

/-- Execution law čl. 15 st. 2: the reserve of the 2026 budget pays urgent and unforeseen expenses that arise in the year. -/
def izvrsavanje : Norm Izdatak Postupak where
  source :=
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law
      act := "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu"
      gazette := "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26", article := "čl. 15 st. 2" }
  enacted := 20251223
  scope s := s.zupanijskiProracun = true ∧ s.dan / 10000 = 2026
  exceptions :=
    [{ source :=
        { jurisdiction := .canton "Zapadnohercegovački", rank := .law
          act := "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu"
          gazette := "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26", article := "čl. 16 st. 1" }
       holds := fun s => s.povecanjeNadleznosti = true ∧ s.odlukaVlade = true }]
  overrides := DrugiZupanijskiZakon "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu"
  deontic := .duty fun s c =>
    c = .placaSeIzZalihe → s.hitan = true ∧ s.nepredviden = true ∧ s.pojavioSeUTijekuGodine = true

/-- Each law's clause puts it before the other: no rule settles the pair. -/
theorem unsettled : ¬ Settled proracuni izvrsavanje ∧ ¬ Settled izvrsavanje proracuni :=
  ⟨fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩),
   fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩)⟩

/-- On 1 September 2026 the Government decides to pay from the reserve for an event known when the budget was made. -/
def witness (hitan : Bool) : Izdatak := ⟨true, 20260901, hitan, false, false, false, true, false⟩

/-- Whether or not the foreseen expense is urgent, the budget law allows its payment from the reserve and the execution law does
not. -/
theorem conflict_ma_koliko_hitno (hitan : Bool) : GenuineConflictAt proracuni izvrsavanje (witness hitan) := by
  have h1 : 20260417 ≤ (witness hitan).dan := by show 20260417 ≤ 20260901; omega
  have h2 : (witness hitan).dan / 10000 = 2026 := by show 20260901 / 10000 = 2026; omega
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨h1, rfl, rfl⟩, ⟨⟨rfl, h2⟩, ?_⟩,
    .placaSeIzZalihe, rfl, ?_⟩, unsettled⟩
  · intro e he
    rw [List.mem_singleton.1 he]
    simp [witness]
  · intro h
    exact absurd (h rfl).2.1 (by simp [witness])

/-- The Government's decision to pay a foreseen, not urgent expense from the reserve: allowed by the budget law, outside the
purposes of the execution law. -/
theorem conflict : GenuineConflict proracuni izvrsavanje := ⟨witness false, conflict_ma_koliko_hitno false⟩

/-- Control: an urgent and unforeseen expense that arose in the year may be paid under both. -/
theorem no_collision_hitno_nepredvideno (s : Izdatak) (h1 : s.hitan = true) (h2 : s.nepredviden = true)
    (h3 : s.pojavioSeUTijekuGodine = true) : ¬ Collide proracuni izvrsavanje s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => ⟨h1, h2, h3⟩

end BihLaw.Findings.Bih1587CrossCheck
