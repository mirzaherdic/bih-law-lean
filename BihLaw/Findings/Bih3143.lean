import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3143: child of a parent who acquires citizenship under the treaty with SR Yugoslavia (Serbia): certified consent of the other parent (FBiH citizenship rulebook 85/16 čl. 31 st. 4 tač. e) vs acquisition at the request of the acquiring parent (treaty čl. 4)

Formalized in MH-2162. Rulebook: 85/16, 38/22, 26/25. Treaty: Službeni glasnik BiH – Međunarodni ugovori 4/03.

* Treaty Čl. 4: 'Dijete mlađe od 18 godina života može steći državljanstvo druge države ugovornice na zahtjev roditelja koji stiče dvojno državljanstvo po ovom
  ugovoru, ako s tim roditeljem boravi na teritoriji države ugovornice čije državljanstvo stiče ili u inostranstvu. Ako je dijete starije od 14 godina,
  potrebna je i njegova saglasnost.'
* Rulebook čl. 31 st. 4: 'Za prijem djece u državljanstvo Federacije prema članu 4. Ugovora, stranka je dužna uz zahtjev za dijete priložiti i
  sljedeću dokumentaciju: … e) ovjerenu izjavu od nadležnog organa o saglasnosti drugog roditelja za prijem djeteta u državljanstvo; …'

**What follows without the statement.** By čl. 59 st. 1 and 4 the Federal Ministry decides on the proofs of čl. 24 to 32 once 'kompletna dokumentacija' is there, so
citizenship cannot be granted without it: an inference from čl. 59 with 'dužna'.

**Family law** (read for this finding). FBiH Porodični zakon čl. 141 st. 1: parents care for the child 'zajednički, sporazumno i ravnopravno', which may ask for the
agreement of both on its citizenship. But by čl. 141 st. 2 only one parent cares for the child 'ako je drugi roditelj umro', is missing, of unknown residence or has
lost parental care, and by čl. 142 st. 1 the parent the child lives with decides alone where the other is prevented, of unknown residence, does not pay
maintenance or cannot be reached: 'nije potrebna saglasnost drugog roditelja'. So the witness is the child of a widower: no family-law rule asks for a consent and nobody
can give it, and tač. e makes no exception. Reading family law into the treaty as an exception for shared care changes nothing for that child
(`conflict_with_family_law`); it does remove the case of a mother who shares the care and refuses (`no_collision_if_shared_care`).

**The treaty speaks to the persons**, says on whose request the child acquires, and names one consent, the child's above 14. FBiH law čl. 15 and rulebook čl. 30
apply it. **'Može steći'** gives no right to a favourable decision; the rulebook closes even the possibility. **Procedure**: treaty čl. 1 st. 4 leaves it to national law for
čl. 1 st. 2 and 3; whose will is needed is a condition of čl. 4.

**Priority.** FBiH Constitution čl. VII.3 ('preovladava međunarodni ugovor') names the norm to apply (`outranks`) and does not settle a clash of a bylaw with a higher
norm of another order.

Modelling choices.
* A situation is a request to grant a child the citizenship of the Federation under čl. 4. Conduct: whether it is granted.
-/

namespace BihLaw.Findings.Bih3143

open BihLaw

/-- The other parent. -/
inductive Other where
  /-- shares the care of the child (čl. 141 st. 1) -/
  | sharesCare
  /-- dead, missing, of unknown residence, without parental care, or otherwise in the cases of čl. 141 st. 2 and 142 st. 1 -/
  | noSay
  deriving DecidableEq, Repr

structure Request where
  /-- the child's age in years -/
  age : Nat
  /-- a parent acquires dual citizenship under the treaty and asks for the child's -/
  parentAsks : Bool
  /-- the child stays with that parent, in BiH or in a third state -/
  staysWithParent : Bool
  /-- the child agrees (asked for above 14) -/
  childAgrees : Bool
  other : Other
  /-- the other parent's certified statement of consent exists -/
  consent : Bool
  deriving Repr

/-- Treaty čl. 4 (quoted above). Conditions encoded: under 18; the parent acquiring under the treaty asks; the child stays with that parent in BiH or
abroad; above 14 the child agrees. Allowed: a grant. -/
def treaty : Norm Request Bool :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Ugovor o dvojnom državljanstvu između Bosne i Hercegovine i Savezne Republike Jugoslavije",
        gazette := "Službeni glasnik BiH – Međunarodni ugovori 4/03", article := "čl. 4" }
    scope := fun r => r.age < 18 ∧ r.parentAsks = true ∧ r.staysWithParent = true ∧ (14 < r.age → r.childAgrees = true)
    outranks := fun src => src.jurisdiction = .fbih ∧ src.rank ≠ .constitution
    deontic := .permission fun _ granted => granted = true }

/-- The treaty with the agreement of parents who share the care read into it. -/
def treatyWithFamilyLaw : Norm Request Bool :=
  { treaty with
    exceptions := [{
      source := { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
                  gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article := "čl. 141 st. 1" }
      holds := fun r => r.other = .sharesCare ∧ r.consent = false }] }

/-- Rulebook čl. 31 st. 4 tač. e (quoted above). Condition encoded: a request for a child under čl. 4 of the treaty. Compliant: no grant without the other
parent's statement. -/
def statement : Norm Request Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana",
        gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25", article := "čl. 31 st. 4 tač. e" }
    scope := fun r => r.parentAsks = true
    deontic := .duty fun r granted => granted = true → r.consent = true }

/-- An eight-year-old who lives in Tuzla with the father, a citizen of Serbia acquiring citizenship under the treaty. The mother is dead. -/
def widowersChild : Request := ⟨8, true, true, false, .noSay, false⟩

/-- Witness: `widowersChild`. The treaty lets the child acquire the citizenship at the father's request; the rulebook asks for a statement nobody can give. -/
theorem conflict : GenuineConflict treaty statement :=
  ⟨widowersChild,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl,
      true, rfl, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same with family law read into the treaty. -/
theorem conflict_with_family_law : GenuineConflict treatyWithFamilyLaw statement :=
  ⟨widowersChild,
    ⟨⟨⟨by decide, rfl, rfl, by decide⟩, by
        intro e he hh
        cases he with
        | head => exact Other.noConfusion hh.1
        | tail _ h => cases h⟩,
      Norm.applies_of_no_exceptions rfl rfl, true, rfl, fun h => Bool.noConfusion (h rfl)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: so read, a parent who shares the care and refuses raises no collision. -/
theorem no_collision_if_shared_care (r : Request) (h : r.other = .sharesCare) : ¬ Collide treatyWithFamilyLaw statement r := by
  intro ⟨ha, _, _, _, hn⟩
  cases hc : r.consent with
  | true => exact hn fun _ => hc
  | false => exact ha.2 _ (List.Mem.head _) ⟨h, hc⟩

/-- Control: with the statement nothing collides. -/
theorem no_collision_if_consent (r : Request) (h : r.consent = true) : ¬ Collide treaty statement r :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih3143
