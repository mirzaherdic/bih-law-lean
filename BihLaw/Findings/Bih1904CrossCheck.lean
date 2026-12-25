import BihLaw.Defeasible

/-!
# BIH-1904, cross-check (MH-1734)

Second formalization, written without reading `BihLaw.Findings.Bih1904` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1734 and the text in `corpus/`.

**The law** (Zakon o jedinstvenom matičnom broju). Čl. 47 st. 1: "U roku od šest mjeseci od dana stupanja na snagu ovog
zakona, državljanin BiH koji živi u inostranstvu a kojem nije dodijeljen JMB prema ranijim propisima, zahtjev za dodjelu JMB
podnosi najbližem DKP-u … Ministarstvo civilnih poslova BiH – MCP dokumentaciju dalje prosljeđuje nadležnom organu u mjestu
posljednjeg prebivališta lica, a ako takvog mjesta nema, nadležnom organu u mjestu u BiH sa kojim lice može uspostaviti
efektivnu vezu." St. 2: "Nadležni organ je dužan da izda JMB u roku od tri mjeseca od dana prijema zahtjeva iz prethodnog
stava." So the authority that receives the file assigns the number, and čl. 16 st. 1 allows one number only.

**The rulebook** (39/02, 2/09). Čl. 2 st. 5: "Državljaninu BiH koji nema prebivalište na području BiH, a nije mu određen JMB po
dosadašnjim propisima, JMB će odrediti nadležni organ po mjestu upisa u matičnu knjigu rođenih u BiH." Čl. 5 st. 5 (2/09)
says it again.

**Time.** The law was published on 28. 12. 2001 and entered into force 90 days later (čl. 57), on 28. 3. 2002; its six months
ended on 28. 9. 2002, before the rulebook entered into force on 24. 12. 2002 (its čl. 25). The six months bind the applicant;
the law nowhere says that a later applicant gets no number (čl. 2 st. 1: "Svakom državljaninu BiH … dodjeljuje se JMB") and
has no other route for one. But the conflict does not need that reading: an application filed in time could still be waiting
for its number, within the three months of st. 2, when the rulebook came into force. `witness` is such a case.

**Other articles of the law.** Čl. 8 gives the number of citizens born in BiH to the authority of the place of entry in the
register of births, the rulebook's place. It is read here with čl. 9 (assignment ex officio 'prilikom upisa u matične knjige
rođenih', within 15 days): it is the rule for entries made under the law. For those left without a number by the earlier rules
čl. 46 to 50 have their own rules, by residence, for persons born in BiH too; were čl. 8 to govern them, those articles would be
empty for everyone born in BiH. `no_collision_under_article_8` shows what the other reading gives, and
`conflict_born_abroad` a case čl. 8 cannot reach.
-/

namespace BihLaw.Findings.Bih1904CrossCheck

open BihLaw

/-- Some registration areas of čl. 5. -/
inductive Place where
  | banjaLuka
  | bijeljina
  | centarSarajevo
  | tuzla
  | brcko
  deriving DecidableEq, Repr

/-- The 'nadležni organ' of čl. 3 st. 1: the ministry of the interior of a canton, that of Republika Srpska, or the authority
of Brčko District. -/
inductive Authority where
  | mupKantonaSarajevo
  | mupTuzlanskogKantona
  | mupRS
  | organBrcko
  deriving DecidableEq, Repr

/-- The authority competent at a place (čl. 3 st. 1). Two places may have one authority. -/
def Place.authority : Place → Authority
  | .banjaLuka | .bijeljina => .mupRS
  | .centarSarajevo => .mupKantonaSarajevo
  | .tuzla => .mupTuzlanskogKantona
  | .brcko => .organBrcko

/-- The groups of citizens for which the law has rules of their own. -/
inductive Status where
  | none
  /-- čl. 2 c, čl. 48: a recognised refugee from BiH -/
  | izbjeglica
  /-- čl. 2 d, čl. 49: a displaced person -/
  | raseljenoLice
  /-- čl. 2 f, čl. 50: returned, or in the course of returning, to the pre-conflict residence -/
  | povratnik
  /-- čl. 11: born outside BiH, citizen by naturalisation, adoption or treaty -/
  | naturalizovan
  deriving DecidableEq, Repr

/-- A person without a personal number who asks for one. Days are `YYYYMMDD`. -/
structure Situation where
  /-- citizen of BiH -/
  citizen : Bool
  status : Status
  bornAbroad : Bool
  /-- 'dijete' of the rulebook's čl. 2 st. 3 -/
  child : Bool
  livesAbroad : Bool
  /-- the present residence ('prebivalište') in BiH, if any -/
  residence : Option Place
  /-- the last residence in BiH, if there ever was one -/
  lastResidence : Option Place
  /-- the last residence in BiH of both parents -/
  parentsLastResidence : Option Place
  /-- where the birth is entered in a register of births in BiH, if it is -/
  registerOfBirths : Option Place
  /-- a number was assigned under the rules before the law ('ranijim propisima', 'dosadašnjim propisima') -/
  numberUnderEarlierRules : Bool
  born : Nat
  applied : Nat
  /-- the day on which the number is assigned -/
  day : Nat
  deriving DecidableEq, Repr

def zjmbSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o jedinstvenom matičnom broju"
    gazette := "Službeni glasnik BiH 32/01, 63/08, 103/11, 87/13, 84/15"
    article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o obrascima, načinu određivanja, izdavanja, poništavanja i zamjene jedinstvenog matičnog broja, evidencijama i načinu upisivanja jedinstvenog matičnog broja u matične knjige"
    gazette := "Službeni glasnik BiH 39/02, 2/09"
    article }

/-- A refugee gets the number from the Ministry of Civil Affairs (čl. 48 st. 1), a displaced person at the place of stay
(čl. 49 st. 1), a returnee at the pre-conflict residence (čl. 50 st. 1), a naturalised citizen by čl. 11. -/
def ownRules : List (Exception Situation) :=
  [⟨zjmbSource "čl. 48 st. 1", fun s => s.status = .izbjeglica⟩,
   ⟨zjmbSource "čl. 49 st. 1", fun s => s.status = .raseljenoLice⟩,
   ⟨zjmbSource "čl. 50 st. 1", fun s => s.status = .povratnik⟩,
   ⟨zjmbSource "čl. 11", fun s => s.status = .naturalizovan⟩]

/-- Čl. 47 st. 1 and 2, first case: 'državljanin BiH koji živi u inostranstvu a kojem nije dodijeljen JMB prema ranijim
propisima' (so born before the law), who has had a residence in BiH ('u mjestu posljednjeg prebivališta lica'; the case
'ako takvog mjesta nema' is left out). The authority of that place assigns the number. -/
def lastResidenceAssigns : Norm Situation Authority where
  source := zjmbSource "čl. 47 st. 1"
  enacted := 20020328
  scope s := s.citizen = true ∧ s.livesAbroad = true ∧ s.numberUnderEarlierRules = false ∧ s.born < 20020328 ∧
    s.lastResidence.isSome = true ∧ 20020328 ≤ s.applied ∧ s.applied ≤ s.day
  exceptions := ownRules
  deontic := .duty fun s c => ∃ p, s.lastResidence = some p ∧ c = p.authority

/-- The same, if the six months of čl. 47 st. 1 are a condition of the whole rule: only for applications filed by 28. 9. 2002. -/
def lastResidenceAssignsInTime : Norm Situation Authority :=
  { lastResidenceAssigns with scope := fun s => lastResidenceAssigns.scope s ∧ s.applied ≤ 20020928 }

/-- Čl. 10 st. 1, first sentence: 'Državljaninu BiH rođenom u inostranstvu JMB dodjeljuje nadležni organ u mjestu posljednjeg
prebivališta u BiH roditelja.' Čl. 11 has its own rule. -/
def parentsResidenceAssigns : Norm Situation Authority where
  source := zjmbSource "čl. 10 st. 1"
  enacted := 20020328
  scope s := s.citizen = true ∧ s.bornAbroad = true ∧ s.parentsLastResidence.isSome = true ∧ 20020328 ≤ s.day
  exceptions := ownRules
  deontic := .duty fun s c => ∃ p, s.parentsLastResidence = some p ∧ c = p.authority

/-- The rulebook's čl. 2 st. 5: a citizen 'koji nema prebivalište na području BiH, a nije mu određen JMB po dosadašnjim
propisima', entered in a register of births in BiH. 'Nema' is the present state: for a former residence the same article
writes 'posljednjeg prebivališta' (st. 3). Exceptions: children of citizens born abroad (st. 3), displaced persons (st. 1) and
naturalised citizens (čl. 21). It has none for refugees. In force from 24. 12. 2002. -/
def registerPlaceAssigns : Norm Situation Authority where
  source := rulebookSource "čl. 2 st. 5"
  enacted := 20021224
  scope s := s.citizen = true ∧ s.residence = none ∧ s.numberUnderEarlierRules = false ∧ s.born < 20020328 ∧
    s.registerOfBirths.isSome = true ∧ 20021224 ≤ s.day
  exceptions :=
    [⟨rulebookSource "čl. 2 st. 3", fun s => s.child = true ∧ s.bornAbroad = true⟩,
     ⟨rulebookSource "čl. 2 st. 1", fun s => s.status = .raseljenoLice⟩,
     ⟨rulebookSource "čl. 21 st. 1", fun s => s.status = .naturalizovan⟩]
  deontic := .duty fun s c => ∃ p, s.registerOfBirths = some p ∧ c = p.authority

/-- An adult citizen born in Sarajevo and entered in the register there, whose last residence before moving abroad was Banja
Luka. No number was assigned under the earlier rules. The citizen applied on 20. 9. 2002, within the six months; the
number is assigned on 10. 1. 2003. -/
def witness : Situation :=
  { citizen := true, status := .none, bornAbroad := false, child := false, livesAbroad := true, residence := none
    lastResidence := some .banjaLuka, parentsLastResidence := some .centarSarajevo
    registerOfBirths := some .centarSarajevo, numberUnderEarlierRules := false
    born := 19600515, applied := 20020920, day := 20030110 }

/-- An adult born abroad to parents whose last residence was Banja Luka, as was the person's own; the birth is entered in
the register in Sarajevo. The same dates. -/
def bornAbroadWitness : Situation :=
  { witness with bornAbroad := true, parentsLastResidence := some .banjaLuka }

/-- The case of `witness`, with the application filed in 2024. -/
def lateWitness : Situation := { witness with applied := 20240301, day := 20240401 }

theorem not_excepted_law {s : Situation} (h : s.status = .none) : ∀ e ∈ ownRules, ¬ e.holds s := by
  intro e he
  simp only [ownRules, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl <;> simp [h]

theorem not_excepted_rulebook {s : Situation} (h : s.status = .none) (hc : s.child = false) :
    ∀ e ∈ registerPlaceAssigns.exceptions, ¬ e.holds s := by
  intro e he
  simp only [registerPlaceAssigns, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl <;> simp [h, hc]

/-- Two places with different authorities cannot both decide who assigns the one number. -/
theorem places_clash {x y : Option Place} {p q : Place} (hx : x = some p) (hy : y = some q)
    (hne : p.authority ≠ q.authority) (c : Authority) :
    ¬ ((∃ r, x = some r ∧ c = r.authority) ∧ ∃ r, y = some r ∧ c = r.authority) := by
  subst hx hy
  rintro ⟨⟨r, hr, rfl⟩, t, ht, h⟩
  cases hr
  cases ht
  exact hne h

/-- For the citizen of `witness` the law requires the number from the authority of the last residence, the ministry of
Republika Srpska; the rulebook requires it from the authority of the place of the register, the ministry of Kanton Sarajevo.
There is one number, so one authority. The ranks differ and neither provision gives way to the other. -/
theorem conflict : GenuineConflict lastResidenceAssigns registerPlaceAssigns :=
  ⟨witness,
    ⟨⟨by simp [lastResidenceAssigns, witness], not_excepted_law rfl⟩,
      ⟨by simp [registerPlaceAssigns, witness], not_excepted_rulebook rfl rfl⟩,
      places_clash rfl rfl (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The conflict stands if čl. 47 governs only applications filed within its six months. -/
theorem conflict_in_time : GenuineConflict lastResidenceAssignsInTime registerPlaceAssigns :=
  ⟨witness,
    ⟨⟨by simp [lastResidenceAssignsInTime, lastResidenceAssigns, witness], not_excepted_law rfl⟩,
      ⟨by simp [registerPlaceAssigns, witness], not_excepted_rulebook rfl rfl⟩,
      places_clash rfl rfl (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Where čl. 47 also governs later applications, the two still collide in 2024. -/
theorem collide_late : Collide lastResidenceAssigns registerPlaceAssigns lateWitness :=
  ⟨⟨by simp [lastResidenceAssigns, lateWitness, witness], not_excepted_law rfl⟩,
    ⟨by simp [registerPlaceAssigns, lateWitness, witness], not_excepted_rulebook rfl rfl⟩,
    places_clash rfl rfl (by decide)⟩

/-- For a citizen born abroad čl. 8 is out of question. Whether čl. 47 (own last residence) or čl. 10 (the parents') governs
`bornAbroadWitness`, the law names the authority of Banja Luka and the rulebook that of Sarajevo. -/
theorem conflict_born_abroad :
    GenuineConflictAt lastResidenceAssigns registerPlaceAssigns bornAbroadWitness ∧
      GenuineConflictAt parentsResidenceAssigns registerPlaceAssigns bornAbroadWitness :=
  ⟨⟨⟨⟨by simp [lastResidenceAssigns, bornAbroadWitness, witness], not_excepted_law rfl⟩,
      ⟨by simp [registerPlaceAssigns, bornAbroadWitness, witness], not_excepted_rulebook rfl rfl⟩,
      places_clash rfl rfl (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩,
   ⟨⟨⟨by simp [parentsResidenceAssigns, bornAbroadWitness, witness], not_excepted_law rfl⟩,
      ⟨by simp [registerPlaceAssigns, bornAbroadWitness, witness], not_excepted_rulebook rfl rfl⟩,
      places_clash rfl rfl (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩⟩

/-- *Lex superior*: čl. 47 is the rule to apply in `witness`. -/
theorem law_prevails : Prevails lastResidenceAssigns registerPlaceAssigns witness :=
  (superior_beats_posterior (a := lastResidenceAssigns) (b := registerPlaceAssigns) (s := witness)
    rfl (by decide) (fun h => h) (fun h => h)
    ⟨by simp [lastResidenceAssigns, witness], not_excepted_law rfl⟩
    ⟨by simp [registerPlaceAssigns, witness], not_excepted_rulebook rfl rfl⟩).2

/-- Control: where one authority covers the last residence and the place of the register, both provisions are honoured. -/
theorem no_collision_same_authority {s : Situation} {p q : Place} (hp : s.lastResidence = some p)
    (hq : s.registerOfBirths = some q) (h : p.authority = q.authority) :
    ¬ Collide lastResidenceAssigns registerPlaceAssigns s :=
  fun hc => hc.2.2 p.authority ⟨⟨p, hp, rfl⟩, ⟨q, hq, h⟩⟩

/-- Čl. 8, on the reading not taken: it governs everyone born in BiH, also those left without a number by the earlier rules. -/
def birthPlaceAssigns : Norm Situation Authority where
  source := zjmbSource "čl. 8"
  enacted := 20020328
  scope s := s.citizen = true ∧ s.bornAbroad = false ∧ s.registerOfBirths.isSome = true ∧ 20020328 ≤ s.day
  deontic := .duty fun s c => ∃ p, s.registerOfBirths = some p ∧ c = p.authority

/-- Control: čl. 8 and the rulebook name the same authority. If čl. 8 and not čl. 47 governed citizens born in BiH, only the
cases of `conflict_born_abroad` would be left. -/
theorem no_collision_under_article_8 (s : Situation) : ¬ Collide birthPlaceAssigns registerPlaceAssigns s := by
  rintro ⟨_, hb, hc⟩
  obtain ⟨p, hp⟩ := Option.isSome_iff_exists.mp hb.1.2.2.2.2.1
  exact hc p.authority ⟨⟨p, hp, rfl⟩, ⟨p, hp, rfl⟩⟩

end BihLaw.Findings.Bih1904CrossCheck
