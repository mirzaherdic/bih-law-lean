import BihLaw.Search

/-!
# BihLaw.Benchmark.Bih0015

MH-354 benchmark case 5 (a deadline pair, rejected as settled): service by posting under the Zakon
o upravnom postupku (Službeni glasnik BiH 29/02 … 53/16, `corpus/state/zakon-o-upravnom-postupku`),
čl. 78 st. 2–3 and čl. 87 st. 2–3, encoded afresh into the finite-case search.

čl. 78 st. 2: "Ako je prebivalište ili mjesto boravka lica kojem se dostavljanje ima izvršiti
nepoznato ili ako dostavljač utvrdi da lice … ne stanuje na adresi …, a njegovo sadašnje boravište ili
radno mjesto dostavljač ne može utvrditi, organ … javno će pozvati stranku da preuzme pismeno …";
st. 3: "Dostavljanje se smatra izvršenim po isteku osam dana od dana objavljivanja pismena …"

čl. 87 st. 1: a party or its legal representative who changes residence during the procedure must
notify the authority at once; st. 2: "Ako oni to ne učine, a dostavljač ne može saznati kuda su se
odselili, organ će odrediti da se sva daljnja dostavljanja … vrše stavljanjem pismena na oglasnu
tablu …"; st. 3: "Dostavljanje se smatra izvršenim poslije isteka 15 dana od dana stavljanja
pismena na oglasnu tablu …"

Kept explicit:
* situation: two yes/no features, whether the person's current residence cannot be found (the
  condition of čl. 78 st. 2, which čl. 87 st. 2 repeats as "ne može saznati kuda su se odselili"),
  and whether the party moved during the procedure without notice (čl. 87 st. 1–2).
* conduct: the day, after posting, on which service is deemed done (8 or 15). The places of posting
  (board and website, or board only) are left out of the outcome.
* one act and version.

Results: over all four situations the search finds the party that moved without notice and cannot
be found (8 days against 15); čl. 87 st. 2–3 is strictly narrower, so *lex specialis* settles it:
**no genuine conflict** (the finding is rejected, by a `Settled` theorem of its own module).
-/

namespace BihLaw.Benchmark.Bih0015

open BihLaw.Search

def zup (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službeni glasnik BiH 29/02, 12/04, 88/07, 93/09, 41/13, 53/16", article }

/-- A person to be served: current residence not findable or not; moved without notice or not. -/
structure Service where
  notFindable : Bool
  movedWithoutNotice : Bool
  deriving DecidableEq, Repr

def allCases : Enumeration Service :=
  (Enumeration.bool.prod Enumeration.bool).map (fun p => ⟨p.1, p.2⟩) (fun ⟨a, b⟩ => ⟨(a, b), rfl⟩)

def plain (article : String) (test : Service → Bool) (days : Nat) : FixingNorm Service Nat where
  norm := { source := zup article, scope := fun s => test s = true,
            deontic := .duty fun _ c => c = days }
  test := test
  value := fun _ => days
  test_iff := fun _ => ⟨fun h => ⟨h, fun _ he => nomatch he⟩, fun h => h.1⟩
  fixes := rfl

def cl78 : FixingNorm Service Nat := plain "čl. 78 st. 2–3" (fun s => s.notFindable) 8
def cl87 : FixingNorm Service Nat :=
  plain "čl. 87 st. 2–3" (fun s => s.notFindable && s.movedWithoutNotice) 15

theorem search : report [cl78, cl87] allCases.all =
    [(⟨true, true⟩, "čl. 78 st. 2–3", "čl. 87 st. 2–3"),
     (⟨true, true⟩, "čl. 87 st. 2–3", "čl. 78 st. 2–3")] := by
  decide

theorem found :
    (⟨true, true⟩, cl87.toDRule, cl78.toDRule) ∈ collisions [cl78, cl87] allCases.all :=
  mem_of_collide (List.Mem.tail _ (List.Mem.head _)) (List.Mem.head _) (allCases.complete _)
    ((FixingNorm.collide_iff _ _ _).2 ⟨rfl, rfl, by decide⟩)

/-- The raw collision the search returned. -/
def candidate : Candidate cl87.norm cl78.norm := Candidate.ofMem found

/-- čl. 87 st. 2–3 is strictly narrower than čl. 78 st. 2–3 in the same act. -/
theorem settled : Settled cl87.norm cl78.norm :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t h => by
        show t.notFindable = true
        have h' : (t.notFindable && t.movedWithoutNotice) = true := h
        cases hf : t.notFindable <;> simp_all,
      ⟨⟨true, false⟩, rfl, fun h => Bool.false_ne_true h⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict cl87.norm cl78.norm :=
  not_genuineConflict_of_settled (.inl settled)

end BihLaw.Benchmark.Bih0015
