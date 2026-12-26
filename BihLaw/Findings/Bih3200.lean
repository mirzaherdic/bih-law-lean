import BihLaw.Findings.Bih3196

/-!
# BIH-3200: fine for a legal person that files no excise return in time: 300 KM (state Zakon o akcizama čl. 41 st. 2) vs no less than 500 KM for a legal person (state Zakon o prekršajima čl. 19 st. 2)

Formalized in MH-2402. The situation type, the text of ZP čl. 19 and the reading that it reaches the power to fine under an older law are in
`BihLaw.Findings.Bih3196`.

**The excise law** ("ZA"): Zakon o akcizama u Bosni i Hercegovini, Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22.
* čl. 41 st. 2: 'Novčanom kaznom u iznosu od 300 KM kaznit će se za prekršaj pravno lice i preduzetnik ako ne podnesu prijavu akcize u roku iz člana 27.
  ovog zakona.' As in 49/09 (published 22. 6. 2009, in force on the eighth day, čl. 48); no amendment touched st. 2.
* čl. 27 st. 3: the return is filed 'do 10. u mjesecu po isteku poreskog perioda'.
* čl. 40: 'Na postupke i procedure koji nisu regulirani ovim zakonom primjenjuju se odredbe Zakona o postupku indirektnog oporezivanja.'

**The indirect tax procedure law** ("ZPIO", 89/05, 100/13).
* čl. 120 st. 1: 'Prekršaj indirektnih poreza je nepodnošenje prijava indirektnih poreza ili isprava u zakonom propisanom roku za svaki indirektni porez.'
  St. 2: without economic damage 'kazna se propisuje u fiksnom iznosu od 500 KM'; st. 3: with 'ekonomska šteta za UIO ili ekonomski rizik javnim
  prihodima' 'u fiksnom iznosu od 1.000 KM'.
* čl. 103 st. 3: 'Odgovorno lice ne može za isto činjenje ili nečinjenje biti sankcionirano za prekršaj više od jednog propisa sankcija. U slučaju da činjenje
  ili nečinjenje može biti prekršaj više od jednog propisa sankcija, primjenjuje se propis za najveću sankciju.'
* čl. 108 st. 1: misdemeanours are those 'utvrđeni i sankcionirani u ovom ili bilo kojemm drugom zakonu o indirektnim porezima'.
Čl. 120 punishes the breach of the time limit the excise law sets, so a late excise return is one misdemeanour that two rules describe.

**Do the 300 KM ever apply? Two readings; the texts do not decide between them.**
* *The excise law's own fine applies* (`conflict`). ZA is later and strictly narrower than čl. 120, so it displaces that article for the excise return
  (`settled_over_cl120`), and čl. 103 st. 3 has no second rule left to choose. On the other reading the 300 KM would never have applied to anybody
  (`never_applies_if_gravest_rule`).
* *The gravest rule applies* (`no_conflict_if_gravest_rule`). Čl. 103 st. 3 is written for the case that two rules meet, whatever their order, and čl. 108 st. 1 takes
  in every indirect tax law; ZA says nothing against it. Then 500 or 1.000 KM are due and nothing collides.

**Priority against ZP.** One legal order, one rank, no clause. The 500 KM are from 36/14 (in force 20. 5. 2014): ZA is earlier and narrower, ZP later and general.
Unsettled. Dated by 41/07 the limit would be the earlier one, and ZA would prevail (`settled_if_limit_dated_by_41_07`).
-/

namespace BihLaw.Findings.Bih3200

open BihLaw BihLaw.Patterns BihLaw.Findings.Bih3196

def zaSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22", article := article }

/-- A fixed fine of `k` KM, halved where ZPIO čl. 112 applies. -/
def fixed (k : Nat) (c : Case) : Fine := ⟨k * 100 / (if c.halved then 2 else 1)⟩

/-- ZA čl. 41 st. 2 (quoted above). Conditions: a legal person or a sole trader ('preduzetnik'); the excise return of čl. 27 not filed in time.
Exception: ZPIO čl. 104, which covers the misdemeanours of every indirect tax law. -/
def cl41_2 : Norm Case Fine :=
  { source := zaSource "čl. 41 st. 2"
    enacted := 20090630
    scope := fun c => (c.offender = .legal ∨ c.offender = .trader) ∧ c.provision = .exciseReturn
    exceptions := [excusedException]
    deontic := .duty fun c f => f = fixed 300 c }

/-- The fine of ZPIO čl. 120 st. 2 and 3, in KM. -/
def lateFine (c : Case) : Nat := if c.damage then 1000 else 500

/-- ZPIO čl. 120 (quoted above). Condition: the return or document of any indirect tax not filed in time. Every kind of offender. The clause of čl. 2 st. 2 is
left out: it is earlier than ZA and speaks of the laws it found (`docs/method/conflicts.md`, "Two laws that each claim priority"); the other reading is
`unsettled_if_clause_reaches_later_laws`. -/
def cl120 : Norm Case Fine :=
  { source := zpioSource "čl. 120"
    enacted := 20051231
    scope := fun c => c.provision = .exciseReturn ∨ c.provision = .otherReturn
    exceptions := [excusedException]
    deontic := .duty fun c f => f = fixed (lateFine c) c }

/-! ## Reading 1: the excise law's own fine applies -/

/-- A company that files its excise return late, without damage to the Authority. -/
def witness : Case := { offender := .legal, provision := .exciseReturn }

/-- The witness in words: a brewery registered for excise, a company, files its return for May after 10 June, without a ground that excuses it and without the conditions
of čl. 112. ZA čl. 41 st. 2 fixes the fine at 300 KM; under ZP čl. 19 st. 2 a legal person's fine is at least 500 KM. No amount honours both. This is the reading on
which ZA, later and special, displaces ZPIO čl. 120. -/
theorem conflict : GenuineConflict cl41_2 floor :=
  genuine_of_earlier_special (s := witness)
    ⟨⟨⟨Or.inl rfl, rfl⟩, by simp [cl41_2, excusedException, witness]⟩,
      Norm.applies_of_no_exceptions rfl trivial, fun f ⟨h, h'⟩ => by
        subst h
        exact absurd h' (by decide)⟩
    rfl rfl (by decide) (by decide) (by decide)
    ⟨fun _ _ => trivial, { witness with provision := .otherLaw }, trivial, fun h => Provision.noConfusion h.2⟩

/-- A later and strictly narrower law of the same order and rank is settled over the earlier one, where no clause orders them. -/
theorem settled_of_later_special {a b : Norm Case Fine} (hord : SameOrder a b) (hrank : SameRank a b)
    (hlaw : a.source.rank = .law) (hlt : b.enacted < a.enacted) (hspec : MoreSpecific a b)
    (hya : ¬ a.yields b.source) (hob : ¬ b.overrides a.source) (hotb : ¬ b.outranks a.source) : Settled a b := by
  refine ⟨⟨.specialis, rfl, hord, hrank, hspec⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨hb, ha⟩ => ha (hspec.1 t hb)
  | posterior => exact Nat.lt_asymm hlt hp.2.2.2.2
  | express => exact hp.elim hya (fun h => hob h.1)
  | superior =>
    rcases hp.1 with h | h | h
    · exact Rank.above_ne h.2 hrank.symm
    · have h2 := h.2.1
      rw [← hrank, hlaw] at h2
      exact Rank.noConfusion h2
    · exact hotb h

theorem narrower_than_cl120 : MoreSpecific cl41_2 cl120 :=
  ⟨fun _ h => Or.inl h.2, { witness with provision := .otherReturn }, Or.inr rfl, fun h => Provision.noConfusion h.2⟩

/-- The ground of reading 1: ZA is later and strictly narrower than ZPIO čl. 120, so between these two the 300 KM prevail. -/
theorem settled_over_cl120 : Settled cl41_2 cl120 :=
  settled_of_later_special rfl rfl rfl (by decide) narrower_than_cl120 (fun h => h) (fun h => h) (fun h => h)

/-- If the clause of ZPIO čl. 2 st. 2 reached later laws too, the rules would point opposite ways and ZA would not displace čl. 120. -/
theorem unsettled_if_clause_reaches_later_laws :
    ¬ Settled cl41_2 { cl120 with overrides := fun src => src.act = "Zakon o akcizama u Bosni i Hercegovini" } :=
  fun h => h.2 .express (Or.inr ⟨rfl, rfl, rfl⟩)

/-! ## Reading 2: the gravest rule applies -/

/-- ZPIO čl. 103 st. 3 (quoted above): the excise law's fine gives way where čl. 120 fines the same omission more heavily. Čl. 112 halves both alike. -/
def graverRule : Exception Case :=
  { source := zpioSource "čl. 103 st. 3", holds := fun c => cl120.scope c ∧ 300 < lateFine c }

/-- ZA čl. 41 st. 2 under ZPIO čl. 103 st. 3. -/
def cl41_2_gravest : Norm Case Fine := { cl41_2 with exceptions := [excusedException, graverRule] }

/-- On reading 2 the 300 KM apply in no case: čl. 120 always has the greater fine. -/
theorem never_applies_if_gravest_rule (c : Case) : ¬ cl41_2_gravest.applies c := by
  intro ⟨h, hex⟩
  refine hex graverRule (by simp [cl41_2_gravest]) ⟨Or.inl h.2, ?_⟩
  show 300 < (if c.damage then 1000 else 500)
  split <;> decide

/-- On reading 2 the 300 KM collide with no limit of čl. 19. -/
theorem no_conflict_if_gravest_rule (limit : Norm Case Fine) : ¬ GenuineConflict cl41_2_gravest limit :=
  fun ⟨c, hc, _⟩ => never_applies_if_gravest_rule c hc.1

/-- The fine of čl. 120, which reading 2 applies, meets the least fine of every class of offender (not halved). -/
theorem cl120_meets_floor {c : Case} (h : c.halved = false) : km (Bih2396.least c.offender) ≤ fixed (lateFine c) c := by
  show Bih2396.least c.offender * 100 + 0 ≤ (if c.damage then 1000 else 500) * 100 / (if c.halved then 2 else 1)
  rw [h]
  cases c.offender <;> cases c.damage <;> decide

/-! ## Further controls -/

/-- For a sole trader the 300 KM are within the limits. -/
theorem no_collision_for_trader {c : Case} (h : c.offender = .trader) : ¬ Collide cl41_2 floor c := by
  intro ⟨_, _, hcl⟩
  refine hcl (fixed 300 c) ⟨rfl, ?_⟩
  show Bih2396.least c.offender * 100 + 0 ≤ 300 * 100 / (if c.halved then 2 else 1)
  rw [h]
  cases c.halved <;> decide

/-- If the limit had the date of 41/07 and not of 36/14, which wrote the 500 KM, ZA would be later and special, and the pair settled. -/
theorem settled_if_limit_dated_by_41_07 : Settled cl41_2 { floor with enacted := 20070612 } :=
  settled_of_later_special rfl rfl rfl (by decide)
    ⟨fun _ _ => trivial, { witness with provision := .otherLaw }, trivial, fun h => Provision.noConfusion h.2⟩
    (fun h => h) (fun h => h) (fun h => h)

/-- If čl. 19 speaks to the legislator only, nothing collides. -/
theorem no_conflict_legislator (limit : Norm Case Fine) : ¬ GenuineConflict cl41_2 (legislatorOnly limit) :=
  no_conflict_if_legislator_only limit _ (Or.inl rfl) fun c _ => ⟨fixed 300 c, rfl⟩

end BihLaw.Findings.Bih3200
