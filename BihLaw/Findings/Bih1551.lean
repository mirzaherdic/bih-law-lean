import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1551 (rejected): joint attorney's offices in Županija Posavska, founded by a joint decision of two councils (Zakon o pravobraniteljstvu čl. 7 st. 3) vs the law's own list of offices (čl. 9)

Rejected in MH-1076. Act: Zakon o pravobraniteljstvu (Narodne novine Županije Posavske 4/21, 11/25), all provisions in the wording of
11/25 where it changed them.

* čl. 7 st. 3: 'Općinsko/gradsko pravobraniteljstvo osniva općinsko/gradsko vijeće, a dva općinska vijeća, ili općinsko i gradsko vijeće,
  mogu zajedničkom odlukom osnovati zajedničko pravobraniteljstvo.'
* čl. 9: 'Općinsko, odnosno gradsko pravobraniteljstvo na području Županije su: 1. Općinsko pravobraniteljstvo Odžak za područje općine
  Odžak i 2. Gradsko pravobraniteljstvo Orašje za područje grada Orašja i općine Domaljevac-Šamac.'

The candidate: the councils of Odžak and Domaljevac-Šamac found a joint office, as čl. 7 st. 3 allows; čl. 9 has no such office.

**The reading adopted (`describes`).** Čl. 9 states which offices there are; it does not bind the councils' choice. The act itself says so:
* the councils found the offices (čl. 7 st. 3), and the founding decision sets the office's name, seat, start and manner of ending its work
  (čl. 7 st. 4). Čl. 9 founds nothing ('su', not 'osniva se') and can only repeat what the decisions set;
* its item 2 is itself a joint office of the kind of čl. 7 st. 3, a city's and a municipality's, and the act treats a joint office as the work
  of the councils' decision (čl. 14 st. 4 'na temelju Odluke iz članka 7. stavka (3)', čl. 31 st. 3);
* 11/25 replaced čl. 7 st. 3 and čl. 9 together (its čl. 5 and 6), and gave the councils the choice in words ('dva općinska vijeća') that a
  binding list would leave without any use. The act of 2021 already had both, a list with the same joint office and the councils' power;
* čl. 9 has no word of prohibition and no other provision attaches a consequence to another arrangement.
So čl. 9 asks only that, where the councils have decided nothing else, the offices are the two of the list. A joint decision and čl. 9 are
then both honoured, and nothing collides (`no_collision`).

**The other readings.**
* `bindsNamed`: čl. 9 fixes, by name, the offices of Odžak, Orašje and Domaljevac-Šamac. Then it collides with čl. 7 st. 3 (`collide_named`),
  but it is the special rule: čl. 7 st. 3 names no unit and holds for every municipality there is or will be in the canton (a municipality is
  set up by law, a city by federal law: Zakon o lokalnoj samoupravi Županije Posavske čl. 6, 7). *Lex specialis* settles it (`settled_named`).
* `closed`: čl. 9 forbids every office it does not list, for whatever unit. Only then do both rules govern the same cases and the conflict would
  be genuine (`conflict_if_closed`). It is not adopted: the article does not say it, and it would take from čl. 7 st. 3 all its effect
  beyond the one joint office already listed.

Modelling choices. Situation: two units whose councils consider a joint office. The units are Odžak, Orašje, Domaljevac-Šamac and any further
municipality (`further n`); no second city is modelled, for either norm. Conduct: whether the councils decide jointly, and which office results.
-/

namespace BihLaw.Findings.Bih1551

/-- Units of local self-government in the canton. -/
inductive LocalUnit where
  | odzak
  /-- The city. -/
  | orasje
  | domaljevacSamac
  /-- A municipality set up later, which čl. 9 does not name. -/
  | further (n : Nat)
  deriving Repr, DecidableEq

/-- Two units whose councils consider a joint attorney's office. -/
structure Pair where
  first : LocalUnit
  second : LocalUnit
  deriving Repr

/-- The pair čl. 9 item 2 joins. -/
def Pair.listed (s : Pair) : Prop :=
  (s.first = .orasje ∧ s.second = .domaljevacSamac) ∨ (s.first = .domaljevacSamac ∧ s.second = .orasje)

/-- What the councils do and what offices there are for the two units. -/
structure Conduct where
  /-- The two councils adopt a joint decision under čl. 7 st. 3. -/
  jointDecision : Bool
  /-- The two units have one joint office. -/
  jointOffice : Bool
  deriving Repr

def zopSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o pravobraniteljstvu",
    gazette := "Narodne novine Županije Posavske 4/21, 11/25", article }

/-- čl. 7 st. 3 (quoted above). Conditions encoded: two different units, two municipalities or a municipality and the city. Allowed: a joint
decision that founds a joint office. -/
def councilsMay : Norm Pair Conduct :=
  { source := zopSrc "čl. 7 st. 3"
    scope := fun s => s.first ≠ s.second
    deontic := .permission fun _ c => c.jointDecision = true ∧ c.jointOffice = true }

/-- What čl. 9 is read to do. -/
inductive Reading where
  | describes
  | bindsNamed
  | closed
  deriving Repr, DecidableEq

/-- čl. 9 (quoted above). Conditions encoded: two different units; on `bindsNamed` at least one of them is named in the list. Compliant: the
two have a joint office exactly if the list joins them; on `describes`, only as long as the councils have not decided jointly. -/
def list (r : Reading) : Norm Pair Conduct :=
  { source := zopSrc "čl. 9"
    scope := fun s => s.first ≠ s.second ∧
      (r = .bindsNamed → ¬ ((∃ n, s.first = .further n) ∧ ∃ n, s.second = .further n))
    deontic := .duty fun s c =>
      match r with
      | .describes => c.jointDecision = false → (c.jointOffice = true ↔ s.listed)
      | _ => c.jointOffice = true ↔ s.listed }

/-- On the adopted reading the two provisions collide for no pair of units: čl. 9 leaves the councils' decision alone. -/
theorem no_collision (s : Pair) : ¬ Collide councilsMay (list .describes) s :=
  fun ⟨_, _, _, ⟨hd, _⟩, hn⟩ => hn (fun hf => Bool.noConfusion (hd.symm.trans hf))

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict councilsMay (list .describes) :=
  fun ⟨s, h⟩ => no_collision s h.1

/-- The candidate's case: the councils of Odžak and Domaljevac-Šamac. -/
def witness : Pair := { first := .odzak, second := .domaljevacSamac }

theorem witness_not_listed : ¬ witness.listed := by
  intro h
  rcases h with ⟨h, _⟩ | ⟨h, _⟩ <;> exact LocalUnit.noConfusion h

/-- If the list binds, for the named units or for all, the candidate's case is a collision. -/
theorem collide_if_binding (r : Reading) (hr : r ≠ .describes) : Collide councilsMay (list r) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl (fun h => LocalUnit.noConfusion h),
    Norm.applies_of_no_exceptions rfl ⟨fun h => LocalUnit.noConfusion h, fun _ ⟨⟨_, h⟩, _⟩ => LocalUnit.noConfusion h⟩,
    ⟨true, true⟩, ⟨rfl, rfl⟩, ?_⟩
  cases r with
  | describes => exact absurd rfl hr
  | bindsNamed => exact fun h => witness_not_listed (h.1 rfl)
  | closed => exact fun h => witness_not_listed (h.1 rfl)

theorem collide_named : Collide councilsMay (list .bindsNamed) witness :=
  collide_if_binding _ (fun h => Reading.noConfusion h)

/-- A rule on the units it names is strictly narrower than one on any two units. -/
theorem named_moreSpecific : MoreSpecific (list .bindsNamed) councilsMay :=
  ⟨fun _ h => h.1, { first := .further 0, second := .further 1 },
    (by show LocalUnit.further 0 ≠ LocalUnit.further 1; decide), fun h => h.2 rfl ⟨⟨0, rfl⟩, ⟨1, rfl⟩⟩⟩

/-- Read as binding for the units it names, čl. 9 prevails as the special rule. -/
theorem settled_named : Settled (list .bindsNamed) councilsMay :=
  settled_specialis_within_act rfl rfl rfl named_moreSpecific (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_named : ¬ GenuineConflict councilsMay (list .bindsNamed) :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled_named) h

/-- Control, the reading not adopted: a list that forbids every other office would leave a genuine conflict. -/
theorem conflict_if_closed : GenuineConflict councilsMay (list .closed) :=
  ⟨witness, collide_if_binding _ (fun h => Reading.noConfusion h),
    unsettled_within_act rfl rfl (fun _ => ⟨fun h => ⟨h, fun e => Reading.noConfusion e⟩, fun h => h.1⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih1551
