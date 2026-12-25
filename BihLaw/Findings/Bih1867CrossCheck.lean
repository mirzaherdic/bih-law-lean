import BihLaw.Defeasible

/-!
# BIH-1867, cross-check (MH-1708)

Second formalization, written without reading `BihLaw.Findings.Bih1867` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1708 and the text in `corpus/`.

**The cantonal law** (Kanton 10, Zakon o ustanovama, Narodne novine Hercegbosanske županije 10/98). Čl. 66 st. 1: "Ustanove, podružnice ustanova i zajednice
ustanova upisuju se u sudski registar ustanova." St. 2: "Sudski registar ustanova vodi županijski sud, na čijem je
području sjedište ustanove." Čl. 1 st. 2 and 3: institutions work without the aim of profit; a legal person that does so
for profit follows the rules on enterprises. St. 3 of čl. 66 takes over the rules on the entry of public enterprises
'na odgovarajući način'; it does not send st. 2 back to them, so it is no clause giving way.

**The federal laws.** Zakon o sudovima čl. 24: "Poslove upisa u registre pravnih lica vrše općinski sudovi u: Bihaću,
Orašju, …, Sarajevu i Livnu za područje cijelog kantona"; čl. 27 st. 1 tač. 5 g) puts these entries among the matters of
the municipal courts, and čl. 28 has no such item for the cantonal courts. The cantonal court of the canton is
the one in Livno, another court than the municipal court in the same town (čl. 25). Zakon o registraciji čl. 8 st. 1: "Registar vode sudovi određeni zakonom kojim se uređuje
organizacija i nadležnost sudova u Federaciji"; st. 2: "Subjekt upisa može biti registriran samo kod nadležnog registarskog suda";
st. 3: only that court may enter data; čl. 3 tač. 3: it is determined by the seat. Čl. 6 st. 2 extends the law to the entry
of legal persons "za koje je zakonom kantona predviđeno da se upisuju u sudski registar": exactly the cantonal institutions.

**Is the register of institutions a register of legal persons?** Yes: an institution becomes a legal person by this entry
(čl. 2 of the cantonal law), and a community of institutions is one too (čl. 61). A branch is not (čl. 9 st. 3), but its
entry is data of the institution's own (čl. 8 st. 7 of the Zakon o registraciji); the witness is an institution.

**Other rules looked at.** 'da obavlja druge poslove određene zakonom' (Zakon o sudovima čl. 28 tač. 3 g) could let another
law give a cantonal court a matter, but not one čl. 24 gives to named municipal courts, and čl. 80 st. 2 puts the Zakon o sudovima
before any contrary law in the Federation. Čl. 80 st. 4 told the cantons to align their laws within 90 days; it does not itself
change them, so the cantonal law stands unaligned. Čl. 76 leaves cases decided before the law's entry into force with the old
courts: the federal scope takes only applications filed from the day the Zakon o registraciji applies at the latest
(31. 12. 2006, its čl. 86).
-/

namespace BihLaw.Findings.Bih1867CrossCheck

open BihLaw

/-- The courts that matter for the canton. -/
inductive Court where
  /-- Županijski (Kantonalni) sud u Livnu, for the whole canton (Zakon o sudovima čl. 25 tač. 10) -/
  | zupanijskiLivno
  /-- Općinski sud u Livnu, which makes the entries for the whole canton (čl. 22 st. 10, čl. 24) -/
  | opcinskiLivno
  /-- Općinski sud u Tomislavgradu (čl. 22 st. 10), not named in čl. 24 -/
  | opcinskiTomislavgrad
  | drugi
  deriving DecidableEq, Repr

/-- Who is entered in a court register. -/
inductive Entrant where
  /-- 'ustanova' (cantonal law čl. 1) -/
  | ustanova
  /-- 'podružnica ustanove' (čl. 9), entered with its institution -/
  | podruznica
  /-- 'zajednica ustanova' (čl. 61) -/
  | zajednica
  /-- a business entity (Zakon o registraciji čl. 3 tač. 9, čl. 5) -/
  | poslovniSubjekt
  deriving DecidableEq, Repr

/-- An application for an entry in a court register. -/
structure Situation where
  entrant : Entrant
  /-- the entrant is set up under the canton's Zakon o ustanovama, which requires the entry (čl. 66 st. 1) -/
  underCantonalLaw : Bool
  /-- a law of the Federation requires the entry (Zakon o registraciji čl. 5, čl. 6 st. 1) -/
  underFederalLaw : Bool
  /-- the activity is carried out for profit (cantonal law čl. 1 st. 2 and 3) -/
  forProfit : Bool
  /-- the seat (of the institution, for a branch) is in the canton -/
  seatInCanton : Bool
  /-- the day the application is filed, `YYYYMMDD` -/
  filed : Nat
  deriving DecidableEq, Repr

/-- How the courts deal with it: which court keeps the register, and which courts make the entry. -/
structure Conduct where
  keeper : Court
  enters : Court → Bool

/-- Čl. 66 st. 1 and 2 with čl. 1 st. 2 and 3: institutions, branches and communities under the cantonal law, not
for profit, with the seat in the area of the cantonal court, which is the whole canton (Zakon o sudovima čl. 25). That
court keeps the register, and the entry of st. 1 is made in the register it keeps. In force from 11. 7. 1998 (čl. 74). -/
def cantonal : Norm Situation Conduct where
  source :=
    { jurisdiction := .canton "10", rank := .law
      act := "Zakon o ustanovama"
      gazette := "Narodne novine Hercegbosanske županije 10/98"
      article := "čl. 66 st. 2" }
  enacted := 19980711
  scope s := s.entrant ≠ .poslovniSubjekt ∧ s.underCantonalLaw = true ∧ s.forProfit = false ∧
    s.seatInCanton = true ∧ 19980711 ≤ s.filed
  deontic := .duty fun _ c => c.keeper = .zupanijskiLivno ∧ c.enters .zupanijskiLivno = true

/-- The conditions of the federal rules: an entry in a court register required by a law of the Federation or of the canton
(Zakon o registraciji čl. 5, 6), the seat in the canton (čl. 3 tač. 3; Zakon o sudovima čl. 24 'za područje cijelog
kantona'), filed when both laws apply. -/
def federalScope (s : Situation) : Prop :=
  (s.underFederalLaw = true ∨ s.underCantonalLaw = true) ∧ s.seatInCanton = true ∧ 20061231 ≤ s.filed

/-- Zakon o sudovima čl. 24: the entries are made by the municipal court in Livno, and by no other court of the canton.
`overrides`: čl. 80 st. 2, "U slučaju da je ovaj Zakon u suprotnosti sa drugim zakonima u Federaciji primjenjivat će se
ovaj Zakon." -/
def courtsAct : Norm Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o sudovima u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21"
      article := "čl. 24" }
  enacted := 20050712
  scope := federalScope
  overrides src := src.rank = .law
  deontic := .duty fun _ c => c.enters .opcinskiLivno = true ∧ ∀ k, c.enters k = true → k = .opcinskiLivno

/-- Zakon o registraciji čl. 8 st. 1 to 3, with čl. 24 of the Zakon o sudovima naming the court: it keeps the register, and
the entrant may be registered only there. -/
def registrationAct : Norm Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o registraciji poslovnih subjekata u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 27/05, 68/05, 43/09, 63/14, 32/19 (presuda Ustavnog suda FBiH), 85/21"
      article := "čl. 8 st. 1, 2; čl. 6 st. 2" }
  scope := federalScope
  deontic := .duty fun _ c => c.keeper = .opcinskiLivno ∧ ∀ k, c.enters k = true → k = .opcinskiLivno

/-- An institution founded under the cantonal law, not for profit, with its seat in the canton, applies for entry on 1. 3. 2022. -/
def witness : Situation := ⟨.ustanova, true, false, false, true, 20220301⟩

theorem cantonal_applies : cantonal.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl, by decide⟩

theorem federal_applies : federalScope witness := ⟨Or.inr rfl, rfl, by decide⟩

/-- The institution of `witness` falls under čl. 66 of the cantonal law, being an institution with its seat in the canton,
and under čl. 24 of the Zakon o sudovima, because the cantonal law requires its entry in a court register. The first
has the entry made in the register of the cantonal court; the second has it made by the municipal court in Livno alone.
The laws are of two legal orders and neither gives way. -/
theorem conflict : GenuineConflict cantonal courtsAct :=
  ⟨witness,
    ⟨cantonal_applies, Norm.applies_of_no_exceptions rfl federal_applies,
      fun _ h => by have := h.2.2 _ h.1.2; cases this⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same institution under čl. 8 of the Zakon o registraciji: two different courts would have to keep its register. -/
theorem conflict_registration : GenuineConflict cantonal registrationAct :=
  ⟨witness,
    ⟨cantonal_applies, Norm.applies_of_no_exceptions rfl federal_applies,
      fun _ h => by have := h.1.1.symm.trans h.2.1; cases this⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The two federal rules agree with each other: the municipal court keeps the register and makes the entry. -/
theorem federal_compatible : ∃ c : Conduct,
    (c.enters .opcinskiLivno = true ∧ ∀ k, c.enters k = true → k = .opcinskiLivno) ∧ c.keeper = .opcinskiLivno :=
  ⟨⟨.opcinskiLivno, fun k => decide (k = .opcinskiLivno)⟩, ⟨rfl, fun _ h => of_decide_eq_true h⟩, rfl⟩

end BihLaw.Findings.Bih1867CrossCheck
