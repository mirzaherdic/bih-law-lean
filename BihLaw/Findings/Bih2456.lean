import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2456 (rejected): search of a customs-sealed vehicle by the Border Police (Zakon o graničnoj kontroli čl. 33 st. 4), and no inspection by another state body without officers of the Indirect Taxation Authority present (Zakon o UIO čl. 14)

Zakon o Upravi za indirektno oporezivanje (Službeni glasnik BiH 89/05); Zakon o graničnoj kontroli (Službeni glasnik BiH 7/25).
Formalized in MH-1847.

**Is čl. 33 st. 4 silent on who must be present? Yes.** It says when the Border Police may search a vehicle and how far (even
taking it apart). It does not say 'without the presence of others', 'alone' or 'notwithstanding other laws'. The only rule of
čl. 33 on presence, st. 5, gives a right to the holder of the vehicle and excludes nobody. Čl. 14 of the other law, headed
'Koordinacija pregleda robe', takes the power from no one: it presupposes that 'drugi inspekcijski ili državni organi' inspect
under their own laws, and says in what company they do so when the goods and vehicle are under customs supervision and seal. A
search with the Authority's officers present honours both (`joint_search`). A text silent on a condition grants no freedom from it,
as decided for BIH-0971 and BIH-1991.

The rest of the two laws agrees. The Border Police cooperates with other bodies, above all the services of integrated border
management (border law čl. 7 st. 4), and the Authority with the State Border Service by name (UIO čl. 13 st. 5). Customs seals may be
removed only by the customs body or with its approval (Zakon o carinskoj politici čl. 84 st. 2). Čl. 33 st. 7 (what falls to the
Authority is handed over after the search) concerns what is found, not who is present. Čl. 75 st. 1 orders a joint check of weapons and ammunition in
every case, sealed or not; that it is written there shows no freedom from čl. 14 elsewhere.

`no_collision` holds even with čl. 33 st. 4 written stronger than it is, as a duty to search.

**The reading not taken**: čl. 33 st. 4 lets the officer search whoever is or is not present (`freePermission`). A search without the
Authority's officers would then be allowed by one law and barred by the other (`collides_if_free`). The conditions of the two
cross: čl. 14 reaches other bodies, goods, and inspections without suspicion; čl. 33 st. 4 reaches vehicles without a seal
(`neither_special`). So *lex specialis* orders neither, and the later law would prevail (`settled_if_free`): no genuine conflict
on that reading either.
-/

namespace BihLaw.Findings.Bih2456

open BihLaw

/-- Who inspects or searches. The Authority itself is outside čl. 14 ('od drugih … organa'). -/
inductive Body where
  | borderPolice
  | otherStateBody
  | authority
  deriving DecidableEq, Repr

/-- What is to be inspected. -/
inductive Object where
  | vehicle
  | goods
  deriving DecidableEq, Repr

structure Case where
  body : Body
  object : Object
  /-- during a border check of a vehicle (border law čl. 30, 31, 33) -/
  borderCheck : Bool
  /-- grounds to suspect hidden persons, prohibited things or things that help to establish identity -/
  suspicion : Bool
  /-- under customs supervision -/
  supervised : Bool
  /-- under customs seal -/
  sealed : Bool
  deriving Repr

/-- What the body does. -/
structure Conduct where
  /-- it inspects or searches -/
  searches : Bool
  /-- authorised officers of the Authority are present -/
  authorityPresent : Bool
  deriving Repr

def uioSrc : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Upravi za indirektno oporezivanje",
    gazette := "Službeni glasnik BiH 89/05", article := "čl. 14" }

def borderSrc : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o graničnoj kontroli",
    gazette := "Službeni glasnik BiH 7/25", article := "čl. 33 st. 4" }

/-- UIO čl. 14: "Pregled robe i prijevoznih sredstava pod carinskim nadzorom i carinskom plombom od drugih inpekcijskih ili državnih
organa ne može se vršiti bez prisustva ovlaštenih lica UIO." (printed so). Conditions: another state body; goods or a vehicle; both supervision and
seal. 'Pregled' is taken to cover a search too, in the candidate's favour. In force since 24. 12. 2005 (čl. 70 st. 1). -/
def presence : Norm Case Conduct :=
  { source := uioSrc
    enacted := 20051224
    scope := fun k => k.body ≠ .authority ∧ k.supervised = true ∧ k.sealed = true
    deontic := .duty fun _ c => c.searches = true → c.authorityPresent = true }

/-- The conditions of border law čl. 33 st. 4: an officer of the Border Police checks a vehicle at the border and there are grounds for suspicion. -/
def searchScope (k : Case) : Prop :=
  k.body = .borderPolice ∧ k.object = .vehicle ∧ k.borderCheck = true ∧ k.suspicion = true

/-- Border law čl. 33 st. 4: "U slučaju kada postoji osnova sumnje da lice u prijevoznom sredstvu prevozi skrivena lica, zabranjene
stvari te stvari koje bi doprinijele utvrđivanju njegovog identiteta ili identiteta drugih putnika, policijski službenik Granične
policije može obaviti pregled ili pretraživanje prijevoznog sredstva ili dijelova prijevoznog sredstva uključujući i njegovo
rastavljanje." Written stronger than it is: the officer *must* search. It says nothing of who is present. In force since
22. 2. 2025, the eighth day after publication on 14. 2. 2025 (čl. 85). -/
def search : Norm Case Conduct :=
  { source := borderSrc
    enacted := 20250222
    scope := searchScope
    deontic := .duty fun _ c => c.searches = true }

/-- A search with the Authority's officers present honours both laws. -/
theorem joint_search :
    ∃ c : Conduct, c.searches = true ∧ (c.searches = true → c.authorityPresent = true) :=
  ⟨⟨true, true⟩, rfl, fun _ => rfl⟩

theorem no_collision (k : Case) : ¬ Collide search presence k :=
  fun ⟨_, _, h⟩ => h ⟨true, true⟩ ⟨rfl, fun _ => rfl⟩

/-- The rejection of BIH-2456. -/
theorem not_genuine : ¬ GenuineConflict search presence :=
  fun ⟨k, h⟩ => no_collision k h.1

/-- The candidate's witness: a sealed lorry under customs supervision, stopped at a border check, with grounds to suspect hidden persons. -/
def lorry : Case := ⟨.borderPolice, .vehicle, true, true, true, true⟩

/-- Both articles govern it: the theorem above is not vacuous. -/
theorem both_apply : search.applies lorry ∧ presence.applies lorry :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨fun h => Body.noConfusion h, rfl, rfl⟩⟩

/-- The reading not taken: the officer may search whoever is or is not present. -/
def freePermission : Norm Case Conduct :=
  { search with deontic := .permission fun _ c => c.searches = true }

/-- On that reading a search without the Authority's officers is allowed by one law and barred by the other. -/
theorem collides_if_free : Collide freePermission presence lorry :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, both_apply.2,
    ⟨true, false⟩, rfl, fun h => Bool.noConfusion (h rfl)⟩

/-- Neither article's conditions contain the other's. For čl. 14 the case shown is the Border Police's own inspection of a sealed vehicle
without suspicion (border law čl. 33 st. 3), so the result does not turn on other bodies or on goods. -/
theorem neither_special :
    ¬ MoreSpecific freePermission presence ∧ ¬ MoreSpecific presence freePermission :=
  ⟨fun h => Bool.noConfusion
      (h.1 ⟨.borderPolice, .vehicle, true, true, false, false⟩ ⟨rfl, rfl, rfl, rfl⟩).2.1,
    fun h => Bool.noConfusion
      (h.1 ⟨.borderPolice, .vehicle, true, false, true, true⟩ ⟨fun h => Body.noConfusion h, rfl, rfl⟩).2.2.2⟩

/-- On that reading the later law prevails and no rule points back. -/
theorem settled_if_free : Settled freePermission presence := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, (by decide : 0 < 20051224),
    (by decide : 20051224 < 20250222)⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact neither_special.2 h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide : ¬ 20250222 < 20051224)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Rank.noConfusion h
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- So there is no genuine conflict on that reading either. -/
theorem not_genuine_if_free : ¬ GenuineConflict freePermission presence :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_if_free) h

end BihLaw.Findings.Bih2456
