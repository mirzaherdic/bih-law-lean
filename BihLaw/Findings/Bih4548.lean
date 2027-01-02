import BihLaw.Defeasible

/-!
# BIH-4548: the second competition for the first grade of secondary school in Kanton Sarajevo

* Law: Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo (27/24) čl. 66 st. 1: 'Učenici se upisuju u prvi razred srednje škole na osnovu
  javnog konkursa koji se objavljuje najkasnije dva mjeseca prije početka školske godine.' Čl. 44 st. 4: 'Školska godina u pravilu počinje 1. septembra'.
* Decision: Odluka o kriterijima za upis učenika u prvi razred srednjih škola Kantona Sarajevo (11/25, 37/25) čl. 4:
  st. 2: 'Prvi konkurs … objavljuje se … najkasnije dva mjeseca prije početka naredne školske godine i otvoren je najmanje pet radnih dana.'
  st. 4: 'Ministarstvo raspisuje drugi konkurs … za srednje škole kao javne ustanove koje ne popune planirana mjesta u prvom konkursnom roku, u skladu sa Planom
  upisa iz člana 2. ove odluke.'
  st. 5: 'Konkurs iz stava (4) ovog člana objavljuje se … najkasnije 15 dana prije početka školske godine i otvoren je tri radna dana.'

**Two duties, not two ceilings.** 'Najkasnije 15 dana' and 'najkasnije dva mjeseca' alone could both be kept by publishing early. But the second competition is called
for the places the first round left free, so it comes after that round has closed. Where the first one was published in the last days st. 2 allows, the second cannot be
published two months before the school year, and the Ministry must still call it.

**The reading taken**: čl. 66 st. 1 speaks of every competition on which pupils enrol. It names one and no second. For this: čl. 65 st. 5 and 10 of the same law do name a
later term (August) for primary schools, and čl. 67 st. 3 fills free places without a competition, only for those who had not applied. Against it: the words may only fix
the regular competition. Then nothing collides (`no_collision_if_first_only`). No clause decides.
-/

namespace BihLaw.Findings.Bih4548

open BihLaw

/-- The cantonal law on primary and secondary schools. Shared with BIH-4549 to BIH-4551. -/
def law (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 27/24", article := article }

/-- The Government's decision on enrolment. Shared with BIH-4549 to BIH-4551. -/
def decision (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw, act := "Odluka o kriterijima za upis učenika u prvi razred srednjih škola Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 11/25, 37/25", article := article }

/-- A law and a bylaw, neither with a clause by which it gives way, are never settled. Shared with BIH-4549 to BIH-4551. -/
theorem unsettled {S C : Type} {a b : Norm S C} {x y : String} (ha : a.source = decision x) (hb : b.source = law y)
    (hya : ¬ a.yields b.source) (hyb : ¬ b.yields a.source) : ¬ Settled a b ∧ ¬ Settled b a :=
  unsettled_of_rank_ne (by rw [ha, hb]; exact fun h => Rank.noConfusion h) hya hyb

/-- The first grade of a secondary school for one school year, after the first competition. Days are calendar days before the school year begins. -/
structure Year where
  /-- The school is a public institution (decision čl. 4 st. 4). -/
  publicInstitution : Bool
  /-- The first round left places of the plan free. -/
  placesFree : Bool
  /-- The day two months before the school year. -/
  twoMonths : Nat
  /-- The day the first competition was published. -/
  firstPublished : Nat
  /-- How long the first competition was open. -/
  firstOpen : Nat

/-- What the Ministry does about a second competition: none, or one published so many days before the school year. -/
abbrev Second := Option Nat

/-- Decision čl. 4 st. 4, 5 (quoted above). Conditions: a public institution with free places. Compliant: a second competition after the first has closed, at least 15
days before the school year. -/
def mustCall : Norm Year Second :=
  { source := decision "čl. 4 st. 4, 5"
    scope := fun s => s.publicInstitution = true ∧ s.placesFree = true
    deontic := .duty fun s c => ∃ d, c = some d ∧ 15 ≤ d ∧ d + s.firstOpen ≤ s.firstPublished }

/-- Law čl. 66 st. 1 (quoted above). No condition beyond enrolment in the first grade of a secondary school. Compliant: no competition later than two months before. -/
def twoMonthsBefore : Norm Year Second :=
  { source := law "čl. 66 st. 1"
    scope := fun _ => True
    deontic := .duty fun s c => ∀ d, c = some d → s.twoMonths ≤ d }

/-- Witness: the first competition was published on 1 July, the last day allowed, for the school year that begins on 1 September (62 days), and was open five working
days (seven days with the weekend). A public school has places left. -/
def witness : Year := { publicInstitution := true, placesFree := true, twoMonths := 62, firstPublished := 62, firstOpen := 7 }

/-- The duties collide whenever the first round closes less than two months before the school year. -/
theorem collide (s : Year) (h : mustCall.scope s) (hlate : s.firstPublished < s.twoMonths + s.firstOpen) : Collide mustCall twoMonthsBefore s := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  rintro c ⟨⟨d, hc, _, hafter⟩, hlaw⟩
  have := hlaw d hc
  omega

/-- The Ministry must call a second competition, which can be published on 8 July at the earliest; the law wants every competition published by 1 July. -/
theorem conflict : GenuineConflict mustCall twoMonthsBefore :=
  ⟨witness, collide witness ⟨rfl, rfl⟩ (by decide), unsettled rfl rfl (fun h => h) (fun h => h)⟩

/-- Control: with a first competition early enough, a second one can keep both. -/
theorem no_collision_if_first_early (s : Year) (h15 : 15 ≤ s.twoMonths) (h : s.twoMonths + s.firstOpen ≤ s.firstPublished) :
    ¬ Collide mustCall twoMonthsBefore s :=
  fun ⟨_, _, hc⟩ => hc (some s.twoMonths) ⟨⟨_, rfl, h15, h⟩, fun _ hd => Option.some.inj hd ▸ Nat.le_refl _⟩

/-- Decision čl. 4 st. 5 read as leave to publish the second competition until 15 days before the school year. -/
def mayCallLate : Norm Year Second :=
  { mustCall with deontic := .permission fun s c => ∃ d, c = some d ∧ 15 ≤ d ∧ d + s.firstOpen ≤ s.firstPublished }

/-- On that reading the pair collides also after an early first competition: published on 1 June (92 days), with the second on 10 August (22 days). -/
theorem conflict_as_permission : GenuineConflict mayCallLate twoMonthsBefore :=
  ⟨{ witness with firstPublished := 92 },
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial,
      some 22, ⟨22, rfl, by decide, by decide⟩, fun h => absurd (h 22 rfl) (by decide)⟩,
    unsettled rfl rfl (fun h => h) (fun h => h)⟩

/-- Law čl. 66 st. 1 read as a rule on the first competition alone: it says nothing on a second one. -/
def firstOnly : Norm Year Second :=
  { twoMonthsBefore with deontic := .duty fun s _ => s.twoMonths ≤ s.firstPublished }

/-- Control: on that reading nothing collides where the first competition was in time and closed at least 15 days before the school year. -/
theorem no_collision_if_first_only (s : Year) (h : s.twoMonths ≤ s.firstPublished) (h15 : 15 + s.firstOpen ≤ s.firstPublished) :
    ¬ Collide mustCall firstOnly s :=
  fun ⟨_, _, hc⟩ => hc (some 15) ⟨⟨15, rfl, Nat.le_refl _, h15⟩, h⟩

end BihLaw.Findings.Bih4548
