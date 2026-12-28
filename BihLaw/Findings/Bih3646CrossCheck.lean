import BihLaw.Defeasible

/-!
# BIH-3646, blind cross-check (MH-2720)

Independent second formalization, from the claim and the corpus text only. Čl. 265 st. 5 and čl. 294 st. 2 both punish the
person who takes and hides property without knowing, by negligence, that it comes from an offence.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'. Prison lasts from 30 days (čl. 43 st. 1);
sentences are counted in full months and 30 days are written as one month. Mitigation (čl. 50, 51) lowers a minimum or gives a milder
kind of penalty; it never lifts a maximum.
-/

namespace BihLaw.Findings.Bih3646CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The sentence for the act: a fine, or prison in months. -/
inductive Sentence where
  | fine
  | prison (months : Nat)

/-- Prison from `lo` to `hi` months, and a fine instead where `fineToo`. -/
def InRange (fineToo : Prop) (lo hi : Nat) : Sentence → Prop
  | .fine => fineToo
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- One person and one piece of property that comes from another's offence. -/
structure Situation where
  /-- the object is a thing ('stvar', čl. 294); 'imovina' also covers money claims and other rights (čl. 2 st. 25) -/
  isThing : Bool
  /-- the object was itself obtained by the offence -/
  fromOffence : Bool
  /-- the object was obtained by selling or exchanging the thing obtained by the offence -/
  proceeds : Bool
  /-- 'kupi, primi u zalog ili na drugi način pribavi' (čl. 294); also 'primi' (čl. 265) -/
  acquires : Bool
  /-- 'prikrije' the object (čl. 294) -/
  hidesObject : Bool
  /-- 'proda' (čl. 294); also 'raspolaže', 'prijenos' (čl. 265) -/
  sells : Bool
  /-- another dealing čl. 265 names: 'zamijeni, drži, … koristi u privrednom ili drugom poslovanju, vrši konverziju' -/
  otherDealing : Bool
  /-- 'prikrije ili pokuša prikriti njihovu prirodu, izvor, lokaciju, raspolaganje, kretanje, vlasništvo ili drugo pravo' -/
  concealsOrigin : Bool
  /-- 'zna' that the object comes from an offence -/
  knows : Bool
  /-- negligence as to the origin (čl. 38). 'Mogao znati' (čl. 294 st. 2) is read as the same negligence, because without it there is no
  guilt (čl. 35 st. 2) -/
  negligent : Bool

/-- Čl. 265 st. 5 with st. 1: 'Ko novac ili drugu imovinu za koju zna da su pribavljeni počinjenjem krivičnog djela, direktno ili indirektno
primi, zamijeni, drži, raspolaže njima, koristi …, vrši konverziju ili njihov prijenos ili na drugi način prikrije ili pokuša prikriti
njihovu prirodu, izvor, …'; st. 5: 'Ako je pri učinjenju … učinilac postupio iz nehata u odnosu na okolnost da su novac ili imovinska korist
pribavljeni krivičnim djelom, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine.'

Two readings are parameters. `listAlone`: the dealings listed are enough by themselves; otherwise 'ili na drugi način' makes them ways
of hiding the origin. `proceedsToo`: what was got for the thing is 'pribavljeno počinjenjem krivičnog djela' too. -/
def laundering (listAlone proceedsToo : Bool) : Norm Situation Sentence where
  source := kz "čl. 265 st. 5, čl. 265 st. 1, čl. 2 st. 24 i 25, čl. 38, čl. 49 st. 1"
  scope s := (s.fromOffence = true ∨ (proceedsToo = true ∧ s.proceeds = true)) ∧ s.knows = false ∧ s.negligent = true ∧
    (s.concealsOrigin = true ∨ (listAlone = true ∧
      (s.acquires = true ∨ s.hidesObject = true ∨ s.sells = true ∨ s.otherDealing = true)))
  deontic := .permission fun _ c => InRange True 1 36 c

/-- Čl. 294 st. 2 with st. 1: 'Ko stvar za koju zna da je pribavljena krivičnim djelom ili ono što je za nju dobijeno prodajom ili zamjenom,
kupi, primi u zalog ili na drugi način pribavi, prikrije ili proda'; st. 2: 'ne znajući da je stvar pribavljena krivičnim djelom, iako je to
po okolnostima slučaja mogao znati, kaznit će se novčanom kaznom ili kaznom zatvora do šest mjeseci.' -/
def concealment : Norm Situation Sentence where
  source := kz "čl. 294 st. 2, čl. 294 st. 1, čl. 35 st. 2, čl. 49 st. 1"
  scope s := s.isThing = true ∧ (s.fromOffence = true ∨ s.proceeds = true) ∧ s.knows = false ∧ s.negligent = true ∧
    (s.acquires = true ∨ s.hidesObject = true ∨ s.sells = true)
  deontic := .duty fun _ c => InRange True 1 6 c

/-- A man buys a stolen car far below its price, does not see that it must be stolen though he should and could, and keeps it out of
sight under other plates, so that where it is and whose it is stays hidden. -/
def witness : Situation :=
  { isThing := true, fromOffence := true, proceeds := false, acquires := true, hidesObject := true, sells := false
    otherDealing := true, concealsOrigin := true, knows := false, negligent := true }

/-- Only čl. 265: the property is a claim, not a thing. -/
def claim : Situation := { witness with isThing := false }
/-- Only čl. 294 unless the listed dealings are enough: he buys the car and hides nothing. -/
def plainPurchase : Situation := { witness with hidesObject := false, otherDealing := false, concealsOrigin := false }
/-- Only čl. 294 unless proceeds count: he takes what the thief got for the car. -/
def proceedsOnly : Situation := { witness with fromOffence := false, proceeds := true }

theorem claim_only (l p : Bool) : ¬ MoreSpecific (laundering l p) concealment :=
  not_moreSpecific_of (t := claim) (by simp [laundering, claim, witness]) (by simp [concealment, claim])

/-- The witness meets both articles under every reading, and čl. 265 allows two years where čl. 294 stops at six months. -/
theorem collide (l p : Bool) : Collide (laundering l p) concealment witness := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 24, ?_, ?_⟩ <;> simp [laundering, concealment, witness, InRange]

theorem conflict_of (l p : Bool) (h : ¬ MoreSpecific concealment (laundering l p)) :
    GenuineConflict (laundering l p) concealment :=
  ⟨witness, collide l p, unsettled_within_act_of_incomparable rfl (claim_only l p) h
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The buyer of a stolen car who hides it. One offence is described twice: the same person, act, thing and harm. Two years of prison are
within čl. 265 st. 5 and above the maximum of čl. 294 st. 2. The conditions cross: only čl. 265 covers claims and other rights, only
čl. 294 the purchase that hides nothing and the proceeds of the thing. No clause gives either priority. -/
theorem conflict : GenuineConflict (laundering false false) concealment :=
  conflict_of false false (not_moreSpecific_of (t := plainPurchase)
    (by simp [concealment, plainPurchase, witness]) (by simp [laundering, plainPurchase]))

/-- The same if proceeds count under čl. 265 but the dealings must hide the origin. -/
theorem conflict_if_proceeds : GenuineConflict (laundering false true) concealment :=
  conflict_of false true (not_moreSpecific_of (t := plainPurchase)
    (by simp [concealment, plainPurchase, witness]) (by simp [laundering, plainPurchase]))

/-- The same if the dealings are enough but proceeds do not count. -/
theorem conflict_if_list_alone : GenuineConflict (laundering true false) concealment :=
  conflict_of true false (not_moreSpecific_of (t := proceedsOnly)
    (by simp [concealment, proceedsOnly, witness]) (by simp [laundering, proceedsOnly]))

/-- Control: only if the dealings are enough by themselves and proceeds count too is čl. 294 st. 2 the narrower rule, and prevails. -/
theorem settled_if_both : Settled concealment (laundering true true) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t h
      obtain ⟨_, ho, hk, hn, ha⟩ := h
      refine ⟨?_, hk, hn, Or.inr ⟨rfl, ?_⟩⟩
      · exact ho.elim Or.inl (fun h => Or.inr ⟨rfl, h⟩)
      · rcases ha with h | h | h
        · exact Or.inl h
        · exact Or.inr (Or.inl h)
        · exact Or.inr (Or.inr (Or.inl h)),
     claim, by simp [laundering, claim, witness], by simp [concealment, claim]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b, InRange True 1 36 a ∧ InRange True 1 6 b := ⟨.prison 24, .prison 3, by simp [InRange]⟩

end BihLaw.Findings.Bih3646CrossCheck
