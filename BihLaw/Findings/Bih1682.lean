import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1682 (rejected): child under two on the front seat, 400–1.000 KM (čl. 234a st. 1 tač. 3a, čl. 34 st. 3) vs 40 KM (čl. 238 st. 1 tač. 1b, čl. 34a)

Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini (Službeni glasnik BiH 6/06 to 35/26, the Parliamentary Assembly's
unofficial consolidation of July 2026). Formalized in MH-1247.

Čl. 34 st. 3: 'U putničkom automobilu na sjedištu suvozača ne smije se prevoziti dijete mlađe od 12 godina.' Čl. 34a st. 1: 'Izuzetno od člana 34.
stav (3) ovog Zakona, u putničkom automobilu vozač može prevoziti dijete mlađe od dvije godine na prednjem sjedištu vozila ako vozilo nema
suvozački zračni jastuk ili je … isključen i ako se dijete prevozi u sigurnosnoj sjedalici postavljenoj suprotno od smjera kretanja vozila, a koja je
pričvršćena …. Dijete u sigurnosnoj sjedalici mora biti vezano.' St. 2 and 3: on the back seat children 'smije prevoziti … samo kada' they are
secured as described.

Reading. Čl. 34a st. 1 is an exception to čl. 34 st. 3. Its first sentence permits; a driver outside its conditions breaks čl. 34 st. 3, not
čl. 34a. What čl. 34a st. 1 itself orders is its last sentence: a child in the seat must be strapped in. So on the front seat čl. 238 tač. 1b
punishes the child carried under the exception but not strapped in, and then čl. 34 st. 3 does not apply; on the back seat it punishes the breach
of st. 2 and 3. The two points never meet (`no_collision`).

The other reading: čl. 172 st. 8 obliges the driver to protect children 'u skladu s članom 34a', so every child under two on the front seat
outside the conditions might be carried 'protivno odredbama člana 34a'. Then the points collide (`collide_other`), but that rule is strictly
narrower (under two, against under twelve), and *lex specialis* gives 40 KM (`settled_other`). No genuine conflict on either reading.
The ranges of st. 1 are for offences that caused no accident; a car (čl. 9 tač. 55) is a condition of both points, as čl. 34 and 34a say.
-/

namespace BihLaw.Findings.Bih1682

open BihLaw

/-- A child carried in a car. -/
structure Case where
  /-- The child's age in months. -/
  months : Nat
  /-- On the front passenger seat ('sjedište suvozača', 'prednje sjedište'); otherwise on the back seat. -/
  front : Bool
  /-- The conditions of čl. 34a st. 1, first sentence: no active airbag, and a child seat facing backwards and fastened as described. -/
  seatConditions : Bool
  /-- The child is strapped into the seat (čl. 34a st. 1, last sentence). -/
  strapped : Bool
  /-- On the back seat, the child is secured as čl. 34a st. 2 or 3 requires for its age. -/
  backSecured : Bool
  /-- The offence caused a traffic accident. -/
  accident : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26", article }

/-- Čl. 234a st. 1 tač. 3a: 'Novčanom kaznom u iznosu od 400,00 KM do 1.000,00 KM kaznit će se za prekršaj: … vozač koji na sjedištu suvozača prevozi
dijete mlađe od 12 godina (član 34. stav (3));'. Allowed: 400 to 1.000 KM. Exception: čl. 34a st. 1, first sentence. -/
def frontSeat : Norm Case Nat :=
  { source := src "čl. 234a st. 1 tač. 3a, čl. 34 st. 3"
    scope := fun s => s.front = true ∧ s.months < 144 ∧ s.accident = false
    exceptions := [{ source := src "čl. 34a st. 1", holds := fun s => s.months < 24 ∧ s.seatConditions = true }]
    deontic := .permission fun _ c => 400 ≤ c ∧ c ≤ 1000 }

/-- Čl. 238 st. 1 tač. 1b: 'Novčanom kaznom u iznosu od 40,00 KM kaznit će se za prekršaj: … vozač koji u putničkom automobilu prevozi dijete protivno
odredbama člana 34a.' Conditions encoded: a child under two on the front seat under the exception and not strapped in (st. 1), or a child
under twelve on the back seat not secured (st. 2, 3). Compliant: 40 KM. -/
def contrary34a : Norm Case Nat :=
  { source := src "čl. 238 st. 1 tač. 1b, čl. 34a"
    scope := fun s => s.accident = false ∧
      ((s.front = true ∧ s.months < 24 ∧ s.seatConditions = true ∧ s.strapped = false) ∨
        (s.front = false ∧ s.months < 144 ∧ s.backSecured = false))
    deontic := .duty fun _ c => c = 40 }

/-- No child is carried contrary to both articles. -/
theorem no_collision (s : Case) : ¬ Collide frontSeat contrary34a s := by
  intro ⟨ha, hb, _⟩
  rcases hb.1.2 with h | h
  · exact ha.2 _ (List.mem_cons_self _ _) ⟨h.2.1, h.2.2.1⟩
  · exact Bool.noConfusion (h.1.symm.trans ha.1.1)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict frontSeat contrary34a :=
  fun ⟨s, h⟩ => no_collision s h.1

/-! ## The other reading -/

/-- Čl. 238 tač. 1b with čl. 34a st. 1 read as a rule of its own: a child under two on the front seat outside the conditions. -/
def contraryOther : Norm Case Nat :=
  { contrary34a with
    source := src "čl. 238 st. 1 tač. 1b, čl. 34a st. 1"
    scope := fun s => s.front = true ∧ s.months < 24 ∧ s.accident = false ∧ s.seatConditions = false }

/-- A one-year-old on the front seat without a child seat. -/
def baby : Case :=
  { months := 12, front := true, seatConditions := false, strapped := false, backSecured := false, accident := false }

theorem collide_other : Collide frontSeat contraryOther baby := by
  refine ⟨⟨⟨rfl, by decide, rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl, rfl⟩,
    500, ⟨by decide, by decide⟩, fun h => absurd h (by decide)⟩
  intro e he h
  simp only [frontSeat, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact Bool.noConfusion h.2

theorem settled_other : Settled contraryOther frontSeat :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Nat.lt_trans h.2.1 (by decide), h.2.2.1⟩,
      { baby with months := 60 }, ⟨rfl, by decide, rfl⟩, fun h => absurd h.2.1 (by decide)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_other : ¬ GenuineConflict frontSeat contraryOther :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled_other) h

end BihLaw.Findings.Bih1682
