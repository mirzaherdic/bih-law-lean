import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3159 (rejected): a gift worth 25 to 300 KM to a member of the High Judicial and Prosecutorial Council: need not be reported (state Zakon o sprečavanju sukoba interesa čl. 15 st. 2) vs must be stated in the yearly report (Zakon o VSTV čl. 86 st. 2 tač. i, 86k)

Formalized in MH-2178.

**The law**
* Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine (18/24; in force 23. 3. 2024, applied from 23. 9. 2024). Čl. 15 st. 2: 'Poklon u vrijednosti do 300 KM nosilac javne funkcije može zadržati i ne treba ga prijaviti.' St. 4: a gift above 300 KM 'ne može
  zadržati i obavezan ga je u roku od tri dana od dana prijema prijaviti i predati instituciji … koja ga je izabrala ili imenovala'. Čl. 5 st. 3: the office-holder 'poštuje zakonske i druge propise kojima se uređuju prava, obaveze i odgovornosti u obavljanju javne funkcije'.
* Zakon o Visokom sudskom i tužilačkom vijeću (25/04 to 50/24), čl. 86 as written by 63/23 (in force 23. 9. 2023, čl. 86 applied from 28. 2. 2025), st. 1: 'Sudije i tužioci dužni su dostavljati Vijeću svoj početni i godišnji izvještaj o imovini i interesima'; st. 2 tač. i: with
  'podatke o poklonima i donacijama primljenim u vezi s vršenjem funkcije u vrijednosti preko 25 KM'. Čl. 86k: 'jednako se primjenjuju na sve članove Vijeća.'

**Whom the law on conflict of interest covers.** On its words the members of the Council and the judges and prosecutors of the state level: čl. 4 tač. a 'izabrano ili imenovano lice', tač. m every institution founded by a law of BiH. A sign against it for the judiciary: čl. 35 st. 8 sends
the initiative for removal to the 'organ vlasti' that appoints, and tač. k defines that as legislative and executive bodies only. If they are outside, nothing collides (`no_collision_if_outside`).

**Why it is rejected.** 'Ne treba ga prijaviti' (st. 2) answers 'obavezan ga je … prijaviti i predati instituciji' (st. 4): the same word, two halves of one rule by value. So st. 2 is an exception of the duty to report to the institution within three days, and says nothing of the yearly report to the
Council (`no_collision`, `not_genuine`). Čl. 5 st. 3 leaves the duties of other laws standing. An inference: st. 2 does not name st. 4.

**If st. 2 freed from every report**, the conditions cross (a gift of 500 KM and a judge of an entity court are under čl. 86 only, a minister under čl. 15 only), and the later law prevails: 18/24 by entry into force (`settled_if_any_report`), čl. 86 if the day of application counted
(`settled_if_dated_by_application`). Neither leaves a genuine conflict. That needs čl. 86 cut down to the cases both laws share (`genuine_if_common_cases_alone`).
-/

namespace BihLaw.Findings.Bih3159

inductive Role where
  /-- an elected or appointed person of the state level outside the judiciary -/
  | minister
  | councilMember
  /-- judge of the Court of BiH or prosecutor of the Prosecutor's Office of BiH -/
  | stateJudge
  | entityJudge
  deriving Repr, DecidableEq

/-- A gift in kind received in connection with the office. -/
structure Gift where
  role : Role
  /-- KM -/
  value : Nat
  deriving Repr

structure Act where
  /-- reported to the institution within three days -/
  toInstitution : Bool
  /-- stated in the yearly report to the Council -/
  inYearlyReport : Bool
  deriving Repr

def zssi (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 18/24", article }

def vstv (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24", article }

/-- 'Nosilac javne funkcije', čl. 4 tač. a and m, on the words. -/
def Holder (g : Gift) : Prop := g.role ≠ .entityJudge

/-- čl. 15 st. 2: the small gift, as an exception of the report to the institution. -/
def smallGift : Exception Gift := { source := zssi "čl. 15 st. 2", holds := fun g => g.value ≤ 300 }

/-- čl. 15 on reporting (st. 4, with st. 2 as its exception). Condition: a gift to an office-holder. Compliant: reported to the institution. -/
def reportToInstitution : Norm Gift Act :=
  { source := zssi "čl. 15 st. 4"
    enacted := 20240323
    scope := Holder
    exceptions := [smallGift]
    deontic := .duty fun _ a => a.toInstitution = true }

/-- Zakon o VSTV čl. 86 st. 1, 2 tač. i, 86k (quoted above). Conditions: a judge, a prosecutor (of any level) or a member of the Council; a gift above 25 KM. Compliant: stated in the yearly report. -/
def yearlyReport : Norm Gift Act :=
  { source := vstv "čl. 86 st. 2 tač. i"
    enacted := 20230923
    scope := fun g => g.role ≠ .minister ∧ 25 < g.value
    deontic := .duty fun _ a => a.inYearlyReport = true }

/-- Both laws can be kept in every case. -/
theorem no_collision (g : Gift) : ¬ Collide reportToInstitution yearlyReport g :=
  fun ⟨_, _, h⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict reportToInstitution yearlyReport := fun ⟨g, h⟩ => no_collision g h.1

/-- A book worth 100 KM to a member of the Council. -/
def book : Gift := { role := .councilMember, value := 100 }

/-- On the reading taken the member reports the book to the Council only. -/
theorem book_only_yearly : ¬ reportToInstitution.applies book ∧ yearlyReport.applies book :=
  ⟨Norm.not_applies_of_defeated ⟨smallGift, List.mem_singleton.2 rfl, (by decide : (100 : Nat) ≤ 300)⟩,
    Norm.applies_of_no_exceptions rfl ⟨by decide, by decide⟩⟩

/-! ## St. 2 as freedom from every report -/

def noReport : Norm Gift Act :=
  { source := zssi "čl. 15 st. 2"
    enacted := 20240323
    scope := fun g => Holder g ∧ g.value ≤ 300
    deontic := .permission fun _ a => a.toInstitution = false ∧ a.inYearlyReport = false }

theorem collide_if_any_report : Collide noReport yearlyReport book :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨(by decide : book.role ≠ .entityJudge), by decide⟩, book_only_yearly.2, ⟨false, false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h⟩

/-- A gift of 500 KM to a member is under čl. 86 only; one of 100 KM to a minister under čl. 15 st. 2 only. -/
theorem crossing : ¬ MoreSpecific yearlyReport noReport ∧ ¬ MoreSpecific noReport yearlyReport :=
  ⟨not_moreSpecific_of (t := ⟨.councilMember, 500⟩) ⟨by decide, by decide⟩ fun h => absurd h.2 (by decide),
    not_moreSpecific_of (t := ⟨.minister, 100⟩) ⟨(by decide : Role.minister ≠ .entityJudge), by decide⟩ fun h => h.1 rfl⟩

/-- Of two norms of two acts of one order and rank, neither narrower and with no clause, the later prevails. -/
theorem settled_posterior {a b : Norm Gift Act} (ho : SameOrder a b) (hr : SameRank a b) (hact : a.source.act ≠ b.source.act)
    (h0 : 0 < b.enacted) (hd : b.enacted < a.enacted) (hs : ¬ MoreSpecific b a) (hsup : ¬ PrevailsBy .superior b a)
    (hya : ¬ a.yields b.source) (hob : ¬ b.overrides a.source) : Settled a b := by
  refine ⟨⟨.posterior, rfl, ho, hr, hact, h0, hd⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hs hp.2.2
  | posterior => exact Nat.lt_asymm hd hp.2.2.2.2
  | superior => exact hsup hp
  | express => exact hp.elim hya fun h => hob h.1

theorem settled_if_any_report : Settled noReport yearlyReport :=
  settled_posterior rfl rfl (by decide) (by decide) (by decide) crossing.1
    (by simp [PrevailsBy, yearlyReport, noReport, vstv, zssi, Rank.Above, StateConstitutionOver]) (fun h => h) (fun h => h)

/-- The two laws dated by the day from which they apply: 23. 9. 2024 and, for čl. 86, 28. 2. 2025. -/
theorem settled_if_dated_by_application :
    Settled { yearlyReport with enacted := 20250228 } { noReport with enacted := 20240923 } :=
  settled_posterior rfl rfl (by decide) (by decide) (by decide) crossing.2
    (by simp [PrevailsBy, yearlyReport, noReport, vstv, zssi, Rank.Above, StateConstitutionOver]) (fun h => h) (fun h => h)

/-- The judiciary and the Council outside the law on conflict of interest. -/
theorem no_collision_if_outside (g : Gift) : ¬ Collide { noReport with scope := fun g => g.role = .minister ∧ g.value ≤ 300 } yearlyReport g :=
  fun ⟨h1, h2, _⟩ => h2.1.1 h1.1.1

/-- The reading not taken: čl. 86 only for the gifts and persons both laws reach. Then it is special and earlier. -/
def commonCases : Norm Gift Act := { yearlyReport with scope := fun g => yearlyReport.scope g ∧ noReport.scope g }

theorem genuine_if_common_cases_alone : GenuineConflict commonCases noReport :=
  ⟨book,
    ⟨Norm.applies_of_no_exceptions rfl ⟨collide_if_any_report.2.1.1, collide_if_any_report.1.1⟩, collide_if_any_report.1, collide_if_any_report.2.2⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.2, ⟨.minister, 100⟩, ⟨(by decide : Role.minister ≠ .entityJudge), by decide⟩, fun h => h.1.1 rfl⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

end BihLaw.Findings.Bih3159
