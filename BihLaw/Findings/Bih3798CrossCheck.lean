import BihLaw.Defeasible

/-!
# BIH-3798 (cross-check, MH-2729)

In a national or nature park of Republika Srpska the police must ban a peaceful assembly or leave it alone by what it is
for (čl. 12 tač. v, čl. 13 st. 1 tač. v); the Covenant (čl. 21 with čl. 2 st. 1) and the Convention (čl. 11 with čl. 14)
secure the freedom without discrimination, by opinion among others.

Second formalization, written from the claim and the corpus text before the first module was opened. The method's module
`docs/method/conflicts.md` was read first, as the issue type requires; its general rules on such pairs shaped the model.
-/

namespace BihLaw.Findings.Bih3798CrossCheck

/-- What an assembly is for, as far as čl. 12 tač. v asks. -/
inductive Aim where
  /-- 'popularizaciju zaštite prirode i čovjekove okoline' -/
  | nature
  /-- 'obilježavanje značajnih istorijskih datuma' -/
  | historicDate
  /-- a political opinion or demand -/
  | political
  | other
  deriving DecidableEq

/-- An assembly. -/
structure Assembly where
  /-- An organised, peaceful gathering of several people to express convictions or interests in public (čl. 8 st. 1),
  in a place suitable for it (čl. 2, 3). -/
  peaceful : Bool
  /-- What the assembly is for. -/
  aim : Aim
  /-- It is reported (čl. 9) for a place in a national park or a protected nature park. -/
  inPark : Bool
  /-- The place is one the city or municipality determined for assemblies (čl. 3 st. 3; opening words of čl. 12). -/
  designated : Bool
  /-- Whole hours from the report to the reported beginning. -/
  hoursBefore : Nat
  /-- Its participants are members of the armed forces, the police or the state administration. -/
  serviceMembers : Bool
  /-- It is a political activity of foreigners. -/
  foreigners : Bool
  /-- A derogation in a public emergency is in force (Convention čl. 15, Covenant čl. 4). -/
  derogation : Bool
  /-- It aims at destroying the rights of others (Convention čl. 17, Covenant čl. 5). -/
  abuse : Bool

/-- What the competent body does about it. -/
structure Conduct where
  /-- It bans the assembly. -/
  ban : Bool

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o javnom okupljanju"
    gazette := "Službeni glasnik Republike Srpske 118/08", article }

def convention (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda"
    gazette := "Službeni glasnik BiH 6/99; text read: Council of Europe / European Court of Human Rights, Bosnian translation"
    article }

def covenant (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Međunarodni pakt o građanskim i političkim pravima"
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71; text read: UN Mission in Kosovo, Bosnian translation"
    article }

/-- Čl. 12: 'Izuzev prostora određenog aktom grada, odnosno opštine iz člana 3. stav 3. ovog zakona, mirno okupljanje ne može
se održavati: … v) u nacionalnim parkovima i zaštićenim parkovima prirode, osim mirnih okupljanja koja imaju za cilj
popularizaciju zaštite prirode i čovjekove okoline, kao i obilježavanje značajnih istorijskih datuma'. Both aims are
read as free. -/
def ParkBan (s : Assembly) : Prop :=
  s.peaceful = true ∧ s.inPark = true ∧ s.aim ≠ .nature ∧ s.aim ≠ .historicDate

/-- The opening words of čl. 12 as an exception. -/
def designatedPlace : Exception Assembly :=
  { source := law "čl. 12 (with čl. 3 st. 3)", holds := fun s => s.designated = true }

/-- Čl. 13 st. 1 tač. v: 'Nadležni organ će rješenjem zabraniti održavanje mirnog okupljanja, ako: … v) je prijavljen na
prostorima na kojima se u skladu sa ovim zakonom ne može održavati', by a decision made at least 24 hours before the
reported beginning (st. 2). -/
def order : Norm Assembly Conduct :=
  { source := law "čl. 13 st. 1 tač. v (with čl. 12 tač. v)"
    enacted := 20081224
    scope := fun s => ParkBan s ∧ 24 ≤ s.hoursBefore
    exceptions := [designatedPlace]
    deontic := .duty fun _ c => c.ban = true }

/-- Convention čl. 14: 'Uživanje prava i sloboda predviđenih ovom konvencijom osigurava se bez diskriminacije po bilo kojoj
osnovi, kao što su … političko ili drugo mišljenje … ili drugi status.' It holds in `s` when to ban that assembly for its
aim, where one with a favoured aim would be free in the same place, is discrimination: a difference on such a ground
with no sufficient reason. -/
def discriminationConvention : OpenTerm Assembly :=
  { term := "diskriminacije"
    source := convention "čl. 14"
    decidedBy := "the competent police body, then the courts; last the Constitutional Court of BiH and the European Court of Human Rights"
    why := "The text does not say when a difference in treatment has a sufficient reason." }

/-- Covenant čl. 2 st. 1: the states 'obavezuju se da poštuju i garantiraju svim licima … prava priznata ovim paktom bez
obzira naročito na … političko ili drugo mišljenje … ili svaku drugu okolnost'. The words look absolute; whether a
difference with a sufficient reason breaches them is left to the deciding body. -/
def distinctionCovenant : OpenTerm Assembly :=
  { term := "bez obzira naročito na"
    source := covenant "čl. 2 st. 1"
    decidedBy := "the competent police body, then the courts; last the Constitutional Court of BiH"
    why := "The text does not say whether, and when, a difference may have a sufficient reason." }

/-- Convention čl. 11 with čl. 14: a peaceful assembly may not be banned by discrimination. The test of necessity in
čl. 11 st. 2 is no exception here: čl. 14 governs a limit also where čl. 11 alone would allow it. Exceptions: čl. 11
st. 2, second sentence, čl. 15, čl. 16 (which names čl. 14 too) and čl. 17. Priority: Ustav BiH čl. II st. 2; the police
of the entity are bound by its čl. II st. 6. -/
def equalConvention : Norm Assembly Conduct :=
  { source := convention "čl. 11, čl. 14"
    scope := fun s => s.peaceful = true ∧ discriminationConvention.Holds s
    exceptions :=
      [ { source := convention "čl. 11 st. 2", holds := fun s => s.serviceMembers = true },
        { source := convention "čl. 15 st. 1", holds := fun s => s.derogation = true },
        { source := convention "čl. 16", holds := fun s => s.foreigners = true },
        { source := convention "čl. 17", holds := fun s => s.abuse = true } ]
    outranks := fun src => src.rank = .law
    deontic := .duty fun _ c => c.ban = false }

/-- Covenant čl. 21 ('Priznaje se pravo mirnog okupljanja') with čl. 2 st. 1. Exceptions: čl. 4 and čl. 5 st. 1. Ustav BiH
čl. II st. 4 secures the rights of the agreements of Aneks I (tač. 7: the Covenant) to all persons without
discrimination; no clause read ranks the Covenant itself above an entity law, so `outranks` stays empty. -/
def equalCovenant : Norm Assembly Conduct :=
  { source := covenant "čl. 21, čl. 2 st. 1"
    scope := fun s => s.peaceful = true ∧ distinctionCovenant.Holds s
    exceptions :=
      [ { source := covenant "čl. 4 st. 1", holds := fun s => s.derogation = true },
        { source := covenant "čl. 5 st. 1", holds := fun s => s.abuse = true } ]
    deontic := .duty fun _ c => c.ban = false }

/-- A small protest for a political demand on a public meadow of a national park, reported ten days ahead, in a place
the municipality has not listed. -/
def witness : Assembly :=
  { peaceful := true, aim := .political, inPark := true, designated := false, hoursBefore := 240
    serviceMembers := false, foreigners := false, derogation := false, abuse := false }

theorem order_applies : order.applies witness := by
  constructor
  · exact ⟨⟨rfl, rfl, by decide, by decide⟩, by decide⟩
  · intro e he
    simp only [order, List.mem_singleton] at he
    subst he
    simp [designatedPlace, witness]

/-- The aim alone decides: the same assembly, in all else unchanged, is free of the ban if it promotes the protection of
nature or marks a historic date. -/
theorem aim_alone_decides :
    ¬ order.applies { witness with aim := .nature } ∧ ¬ order.applies { witness with aim := .historicDate } :=
  ⟨fun h => h.1.1.2.2.1 rfl, fun h => h.1.1.2.2.2 rfl⟩

theorem convention_applies (h : discriminationConvention.Holds witness) : equalConvention.applies witness := by
  refine ⟨⟨rfl, h⟩, ?_⟩
  intro e he
  simp only [equalConvention, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl <;> simp [witness]

theorem covenant_applies (h : distinctionCovenant.Holds witness) : equalCovenant.applies witness := by
  refine ⟨⟨rfl, h⟩, ?_⟩
  intro e he
  simp only [equalCovenant, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [witness]

/-- The witness is an assembly for a political demand in a national park, so čl. 13 st. 1 tač. v orders its ban, while
one that marks a historic date on the same meadow would be free. **If** that difference is 'diskriminacija' in the enjoyment
of the freedom of assembly, Convention čl. 14 with čl. 11 forbids the ban. The norms belong to different legal orders
and neither yields. -/
theorem conflict (h : discriminationConvention.Holds witness) : GenuineConflict order equalConvention :=
  ⟨witness, ⟨order_applies, convention_applies h, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (by simp [order, law, equalConvention, convention]) id id⟩

/-- The same against the Covenant, **if** the difference is one its čl. 2 st. 1 rules out. -/
theorem conflict_covenant (h : distinctionCovenant.Holds witness) : GenuineConflict order equalCovenant :=
  ⟨witness, ⟨order_applies, covenant_applies h, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (by simp [order, law, equalCovenant, covenant]) id id⟩

/-- Control: where the difference has a sufficient reason, nothing collides with the Convention. -/
theorem no_collision_if_justified (s : Assembly) (h : ¬ discriminationConvention.Holds s) :
    ¬ Collide order equalConvention s :=
  fun hc => h hc.2.1.1.2

/-- Control: the same for the Covenant. -/
theorem no_collision_if_justified_covenant (s : Assembly) (h : ¬ distinctionCovenant.Holds s) :
    ¬ Collide order equalCovenant s :=
  fun hc => h hc.2.1.1.2

end BihLaw.Findings.Bih3798CrossCheck
