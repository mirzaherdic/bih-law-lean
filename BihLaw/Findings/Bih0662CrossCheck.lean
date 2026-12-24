import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0662, cross-check (MH-1104)

Second formalization, written without reading `BihLaw.Findings.Bih0662` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-1104 and the texts in
`corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-hercegovini/` (59/07 with 59/09) and
`corpus/canton-tuzlanski/zakon-o-visokom-obrazovanju/` (21/21 consolidated, with 5/22, 11/22, 16/22, 5/25, 14/25
applied by the project).

**The texts.**

* Okvirni zakon čl. 34: "Izbor akademskog osoblja se u svim slučajevima vrši javnim konkursom, u skladu s
  kriterijima određenim zakonom, statutom visokoškolske ustanove i općeprihvaćenim standardima u datoj struci."
* Zakon TK čl. 75 st. 1: "Izbor akademskog osoblja koje zasniva radni odnos na visokoškolskoj ustanovi vrši se javnim
  konkursom …"; st. 6: "Izbor u više zvanje i reizbor akademskog osoblja provodi se objavljivanjem internog konkursa
  na način utvrđen statutom."
* Zakon TK čl. 85 st. 1: "Radni odnos u javnoj visokoškolskoj ustanovi zasniva se putem javnog konkursa, odnosno
  javnog oglasa, izuzev u slučaju napredovanja ili reizbora." It confirms that promotion and re-election go without
  a public competition; it concerns the employment, not the election, and only public institutions, so it is not one
  of the two norms.

**Reading.** Re-election and election to a higher title are elections in the state law's own words: čl. 32 "izbora u
isto ili više zvanje", čl. 33 "s mogućnošću ponovnog izbora", čl. 57 st. 2 "reizbor ili izbor u više zvanje"; čl. 34
adds "u svim slučajevima". 'Interni konkurs' is set in čl. 75 against the 'javni konkurs' of st. 1, which st. 2 has
published in a daily newspaper and on the internet: internal means open to the institution's own staff only. The
criteria of the election are left to law and statute by čl. 34, its form is not. The statute settles how the internal
competition is held (st. 6), not whether it is internal.

**The norms.** Both bind the institution that elects. The conduct is the one competition through which the election is
carried out: public (open to every qualified person) or internal.

**Priority.** Different legal orders: *specialis* and *posterior* do not reach across them. Neither provision has a
clause giving way to the other. Okvirni zakon čl. 63 st. 1 binds the canton ("Zakoni Republike Srpske i kantonalni
zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog zakona"), and st. 2 leaves to the cantons only
"pitanja … koja nisu regulirana ovim zakonom", which this one is not. Neither norm is settled: a genuine conflict.
Transitional rules (Okvirni zakon čl. 57 and 59, TK čl. 154 and 155) concern cases begun before the laws; the
witness is a present one.
-/

namespace BihLaw.Findings.Bih0662CrossCheck

open BihLaw

/-- What the election is for. -/
inductive Election where
  /-- first election at the institution, of a person establishing employment (TK čl. 75 st. 1) -/
  | onEmployment
  /-- election to a higher title of a member of its staff -/
  | higherTitle
  /-- re-election to the same title of a member of its staff -/
  | reelection
  deriving DecidableEq, Repr

/-- One election at a higher education institution in Tuzlanski kanton. -/
structure Situation where
  /-- the person is elected to an academic title ('akademsko osoblje') -/
  academicStaff : Bool
  election : Election
  /-- a theological faculty, school or academy -/
  theological : Bool
  deriving DecidableEq, Repr

/-- The competition through which the election is carried out. -/
inductive Conduct where
  | publicCompetition
  | internalCompetition
  deriving DecidableEq, Repr

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini"
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def tk (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25"
    article }

/-- Okvirni zakon čl. 65: "Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i
akademije." -/
def theologicalState : Exception Situation :=
  { source := okvirni "čl. 65", holds := fun s => s.theological = true }

/-- Zakon TK čl. 160 st. 1: "Odredbe ovog zakona ne odnose se na teološke fakultete i visoke teološke škole." -/
def theologicalCanton : Exception Situation :=
  { source := tk "čl. 160 st. 1", holds := fun s => s.theological = true }

theorem not_theological {n : Norm Situation Conduct} {e : Exception Situation} {s : Situation}
    (hn : n.exceptions = [e]) (hs : n.scope s) (he : ¬ e.holds s) : n.applies s := by
  refine ⟨hs, ?_⟩
  rw [hn]
  intro x hx
  cases List.mem_singleton.mp hx
  exact he

/-- Okvirni zakon čl. 34: "Izbor akademskog osoblja se u svim slučajevima vrši javnim konkursom". Condition: an
election of academic staff, of any kind. -/
def publicAlways : Norm Situation Conduct :=
  { source := okvirni "čl. 34"
    enacted := 20070815
    scope := fun s => s.academicStaff = true
    exceptions := [theologicalState]
    deontic := .duty fun _ c => c = .publicCompetition }

/-- Zakon TK čl. 75 st. 6: "Izbor u više zvanje i reizbor akademskog osoblja provodi se objavljivanjem internog
konkursa". Conditions: academic staff; election to a higher title or re-election; not an election on which employment
is established (st. 1). -/
def internalForStaff : Norm Situation Conduct :=
  { source := tk "čl. 75 st. 6"
    scope := fun s => s.academicStaff = true ∧ (s.election = .higherTitle ∨ s.election = .reelection)
    exceptions := [theologicalCanton]
    deontic := .duty fun _ c => c = .internalCompetition }

/-- An employed docent is re-elected docent. -/
def witness : Situation := { academicStaff := true, election := .reelection, theological := false }

/-- The same person is elected associate professor. -/
def promotion : Situation := { witness with election := .higherTitle }

theorem collide (s : Situation) (h : s = witness ∨ s = promotion) :
    Collide publicAlways internalForStaff s := by
  refine ⟨?_, ?_, ?_⟩
  · refine not_theological rfl ?_ ?_ <;> rcases h with rfl | rfl <;> simp [publicAlways, theologicalState, witness, promotion]
  · refine not_theological rfl ?_ ?_ <;>
      rcases h with rfl | rfl <;> simp [internalForStaff, theologicalCanton, witness, promotion]
  · intro c ⟨h1, h2⟩
    cases h1.symm.trans h2

theorem unsettled : ¬ Settled publicAlways internalForStaff ∧ ¬ Settled internalForStaff publicAlways :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a docent employed at a (non-theological) institution in Tuzlanski kanton stands for re-election. It is
an election of academic staff, so čl. 34 requires a public competition; it is a re-election, so čl. 75 st. 6 requires an
internal one. -/
theorem conflict : GenuineConflict publicAlways internalForStaff :=
  ⟨witness, collide witness (Or.inl rfl), unsettled⟩

/-- The same for an election to a higher title. -/
theorem conflict_promotion : GenuineConflictAt publicAlways internalForStaff promotion :=
  ⟨collide promotion (Or.inr rfl), unsettled⟩

/-- Control: at the first election, with employment, čl. 75 st. 6 does not apply (st. 1 requires a public
competition too). -/
theorem no_collide_on_employment :
    ¬ Collide publicAlways internalForStaff { witness with election := .onEmployment } := by
  intro h
  have := h.2.1.1.2
  simp at this

end BihLaw.Findings.Bih0662CrossCheck
