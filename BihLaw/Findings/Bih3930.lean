import BihLaw.Defeasible

/-!
# BIH-3930: cameras in the common parts of a residential building: a majority that bears the cost may decide (Brčko Zakon o vlasništvu i drugim stvarnim pravima čl. 107 st. 2) vs owners of at least 2/3 of the shares must agree (state Zakon o zaštiti ličnih podataka čl. 57 st. 7)

Formalized in MH-109; corrected in the cross-check MH-2612 (reading 5 and the open term 'improvement').

**The property law.**
* Čl. 107 st. 1: 'Za donošenje odluke o preduzimanju poboljšanja zajedničkih dijelova i uređaja nekretnine potreban je pristanak svih suvlasnika nekretnine, osim za one poslove koji se smatraju vanrednim poslovima.'
* Čl. 107 st. 2: 'Izuzetno, od odredbe stava 1 ovog člana, pristanak svih suvlasnika nije potereban ako suvlasnici koji zajedno imaju većinu suvlasničkih dijelova odluče da se izvrši poboljšanje, i da će oni sami snositi troškove ili se ti troškovi mogu pokriti
  iz rezerve, ne ugrožavajući time mogućnost da se iz rezerve podmire potrebe redovnog održavanja, pod uslovom da ta poboljšanja neće ići suviše na štetu nadglasanih suvlasnika.'
* Čl. 58 st. 1 (through čl. 105 st. 1): regular management needs 'saglasnost suvlasnika čiji dijelovi čine više od jedne polovine'. Čl. 106 lists its tasks ('naročito') and does not name cameras; čl. 60 st. 2: in doubt a task goes beyond regular management.

**The state law** (12/25).
* Čl. 57 st. 7: 'Za uspostavljanje videonadzora u stambenim, odnosno poslovno-stambenim zgradama potrebna je saglasnost suvlasnika koji čine najmanje 2/3 suvlasničkih dijelova. Videonadzorom se može obuhvatiti samo pristup ulasku i izlasku iz stambene zgrade, te
  zajedničke prostorije u stambenim zgradama.'
* Čl. 4 tač. dd: video surveillance is a system 'koji obuhvata stvaranje snimka koji čini ili je namijenjen da čini dio sistema skladištenja'. Čl. 5 st. 2, 3: not for purely personal or household activities; Part Two not for competent authorities in criminal matters.
* Čl. 120: applied after 210 days from entry into force (8. 3. 2025), so from the beginning of October 2025. Čl. 116 st. 2: processing already begun is to be aligned within two years of entry into force: an exception until 8. 3. 2027.
* Čl. 25 st. 1 lets special laws restrict čl. 7, 14 to 24 and 36 only, not čl. 57.

**What collides.** Both articles say how large a share must agree before the cameras go up. With 55 of 100 shares the property law lets the majority proceed at its own cost; the state law does not.

**Readings.**
1. *Permission, or only a dispensation.* Čl. 107 st. 2 says that the consent of all 'nije potreban' if the majority decides. Read as a permission to carry out the improvement, it collides. Read only as lifting st. 1, it leaves room for what other laws ask, and nothing
   collides: `no_collision_if_only_dispensation`. Taken: the first, because st. 2 states in full when the majority may proceed (share, cost, no harm). An inference, and the main objection.
2. *The limits of ownership.* An owner's powers run 'u granicama predviđenim zakonom' (čl. 16 st. 1), 'ako to nije u suprotnosti … sa zakonskim ograničenjima' (st. 2). If each permission of the property law gave way to other laws for that reason, the pair would be settled for the state law: `settled_if_ownership_limits_yield`. Not taken: these articles speak of
   what an owner may do and of what laws may lay down, not of the share by which co-owners decide among themselves.
3. *An improvement, or regular management.* On the second reading a majority is enough as well: `conflict_if_regular_management`.
4. *Čl. 57 st. 7 as the whole quorum.* 'Potrebna je saglasnost … najmanje 2/3' is read as a condition, to which the property law may add. So with 70 of 100 shares and a shared cost the consent of all (st. 1) meets both laws: `no_clash_with_unanimity`. If 2/3 were also
   enough, that case would collide too: `conflict_if_two_thirds_suffice`.

**Two provisions of the Brčko law alone.**
* Čl. 107 st. 1 leaves out 'vanredni poslovi' where the laws of FBiH and RS leave out regular ones. Taken by the letter, an improvement that counts as an extraordinary task stands outside čl. 107, also outside the exception of st. 2, and čl. 60
  st. 1 asks for all co-owners: then nothing collides (`no_collision_if_extraordinary_left_out`). The reading taken: 'vanrednim' is a slip for regular tasks, because the consent of all would otherwise be asked for the ordinary improvements and st. 2 would
  ease only them. An inference.
* Čl. 100 st. 1: 'Popravke na dijelovima zgrade koji služe zgradi kao cjelini, kao i prepravke na zgradi, mogu se vršiti samo na osnovu sporazuma svih etažnih vlasnika.' A camera fixed on a wall repairs and alters nothing; an installation that does alter the building
  is an exception here (`alteration`).

**Open terms.** Whether cameras are an improvement, and whether it harms the outvoted, is for the court; the theorem supposes that they are and that it does not.

**Priority.** An entity or District law against a state law: *specialis* and *posterior* do not reach across legal orders, and on the reading of `conflict` no clause orders the two (the other reading: 5).

5. *The clause for special laws* (added in MH-2612). čl. 207 st. 1: 'Sticanje, promjena, pravni efekti i prestanak stvarnih prava od stupanja na snagu ovog zakona prosuđuju se prema njegovim odredbama, ako ovim ili posebnim zakonom nije drugačije određeno.' If the share by which co-owners decide
   is a legal effect of ownership, the state law is the special law and prevails: `settled_if_special_law_clause`. The clause names acquisition, change, legal effects and end of real rights, not management. The text leaves it open.
-/

namespace BihLaw.Findings.Bih3930

open BihLaw

/-- Cameras planned for the entrance and the common rooms of a residential (or residential and business) building in unit ownership. -/
structure Plan where
  /-- the day the cameras are to be set up, YYYYMMDD -/
  day : Nat
  /-- all co-ownership shares -/
  total : Nat
  /-- the shares of the co-owners who agree -/
  consent : Nat
  /-- those who agree bear the cost themselves -/
  ownCost : Bool
  /-- the reserve covers the cost and still meets the needs of regular maintenance -/
  reserveCovers : Bool
  /-- the system makes recordings that are stored (state law čl. 4 tač. dd) -/
  records : Bool
  /-- purely personal or household activity (state law čl. 5 st. 2) -/
  household : Bool
  /-- a competent authority in criminal matters (state law čl. 5 st. 3) -/
  crimePurpose : Bool
  /-- the processing had begun before the state law applied (state law čl. 116 st. 2) -/
  begunBefore : Bool
  /-- the installation repairs or alters the building (property law čl. 100 st. 1) -/
  altersBuilding : Bool
  /-- the improvement counts as an extraordinary task (property law čl. 60 st. 1, 2) -/
  extraordinary : Bool
  deriving Repr

/-- Whether the cameras are set up on that consent: `true`, they are. -/
abbrev SetUp := Bool

def propertyLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o vlasništvu i drugim stvarnim pravima",
    gazette := "Službeni glasnik Brčko distrikta BiH 8/24 (prečišćeni tekst; 11/01, 8/03, 40/04, 19/07, 26/21, 44/22)", article }

def dataLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka", gazette := "Službeni glasnik BiH 12/25", article }

/-- `Holds`: the work is an improvement of the common parts or devices, not regular management. -/
def isImprovement : OpenTerm Plan :=
  { term := "poboljšanja zajedničkih dijelova i uređaja nekretnine", source := propertyLaw "čl. 107 st. 1"
    decidedBy := "the court, in a dispute between the co-owners"
    why := "the law does not define an improvement and does not name cameras; in doubt a task goes beyond regular management (čl. 60 st. 2)" }

/-- `Holds`: the improvement will not be to the detriment of the outvoted co-owners too much. -/
def noHarm : OpenTerm Plan :=
  { term := "neće ići suviše na štetu nadglasanih suvlasnika", source := propertyLaw "čl. 107 st. 2"
    decidedBy := "the court, in a dispute between the co-owners"
    why := "the article gives no measure of the detriment" }

/-- Conditions of čl. 107 st. 2 (quoted above): an improvement; more than half of the shares; the majority pays, or the reserve can; no detriment to the outvoted. -/
def majorityCase (p : Plan) : Prop :=
  isImprovement.Holds p ∧ p.total < 2 * p.consent ∧ (p.ownCost = true ∨ p.reserveCovers = true) ∧ noHarm.Holds p

/-- Property law čl. 100 st. 1: repairs of the parts that serve the whole building and alterations of the building only by agreement of all unit owners. -/
def alteration : Exception Plan :=
  { source := propertyLaw "čl. 100 st. 1", holds := fun p => p.altersBuilding = true }

/-- Property law čl. 107 st. 2: in that case the improvement may be carried out. -/
def majorityMay : Norm Plan SetUp :=
  { source := propertyLaw "čl. 107 st. 2"
    scope := majorityCase
    exceptions := [alteration]
    deontic := .permission fun _ c => c = true }

/-- Property law čl. 107 st. 1: otherwise an improvement needs the consent of all. -/
def allMust : Norm Plan SetUp :=
  { source := propertyLaw "čl. 107 st. 1"
    scope := fun p => isImprovement.Holds p
    exceptions := [{ source := propertyLaw "čl. 107 st. 2", holds := majorityCase }]
    deontic := .duty fun p c => c = true → p.consent = p.total }

/-- The field of čl. 57 st. 7 of the state law: applied since October 2025, a system that stores recordings, no household activity, no criminal matter. -/
def dataScope (p : Plan) : Prop :=
  20251005 ≤ p.day ∧ p.records = true ∧ p.household = false ∧ p.crimePurpose = false

def alignment : Exception Plan :=
  { source := dataLaw "čl. 116 st. 2", holds := fun p => p.begunBefore = true ∧ p.day ≤ 20270308 }

/-- State law čl. 57 st. 7 (quoted above). Compliant: no cameras unless owners of at least 2/3 of the shares agree. -/
def twoThirds : Norm Plan SetUp :=
  { source := dataLaw "čl. 57 st. 7"
    scope := dataScope
    exceptions := [alignment]
    deontic := .duty fun p c => c = true → 2 * p.total ≤ 3 * p.consent }

/-- June 2026: owners of 55 of 100 shares want cameras at the entrance and pay for them. -/
def witness : Plan :=
  { day := 20260601, total := 100, consent := 55, ownCost := true, reserveCovers := false, records := true, household := false
    crimePurpose := false, begunBefore := false, altersBuilding := false, extraordinary := true }

theorem twoThirds_applies {p : Plan} (h : dataScope p) (hb : p.begunBefore = false) : twoThirds.applies p := by
  refine ⟨h, fun e he => ?_⟩
  simp only [twoThirds, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun hx => Bool.noConfusion (hb.symm.trans hx.1)

theorem unsettled : ¬ Settled majorityMay twoThirds ∧ ¬ Settled twoThirds majorityMay :=
  unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)

theorem not_altering {p : Plan} (h : p.altersBuilding = false) : ∀ e ∈ majorityMay.exceptions, ¬ e.holds p := by
  intro e he
  simp only [majorityMay, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun hx => Bool.noConfusion (h.symm.trans hx)

/-- The witness in words: in June 2026 owners of 55 of the 100 shares of a residential building decide to put recording cameras at the entrance and to pay for them alone; the others are against, and are not harmed. It is an improvement of the common parts decided
by a majority at its own cost, so the property law lets it go ahead. It is video surveillance in a residential building, so the state law forbids it until owners of two thirds of the shares agree. -/
theorem conflict (h : Determined [isImprovement, noHarm] witness) : GenuineConflict majorityMay twoThirds :=
  ⟨witness, ⟨⟨⟨h _ (by simp), by decide, Or.inl rfl, h _ (by simp)⟩, not_altering rfl⟩,
    twoThirds_applies ⟨by decide, rfl, rfl, rfl⟩ rfl, true, rfl, fun hd => absurd (hd rfl) (by decide)⟩, unsettled⟩

/-! ## Controls -/

/-- From two thirds of the shares on nothing collides. -/
theorem no_collision_from_two_thirds (p : Plan) (h : 2 * p.total ≤ 3 * p.consent) : ¬ Collide majorityMay twoThirds p := by
  intro ⟨_, _, _, _, hn⟩
  exact hn fun _ => h

/-- Nor, until 8. 3. 2027, for cameras that ran before the state law applied. -/
theorem no_collision_during_alignment (p : Plan) (hb : p.begunBefore = true) (hd : p.day ≤ 20270308) : ¬ Collide majorityMay twoThirds p :=
  not_collide_of_defeated_right ⟨alignment, List.mem_cons_self _ _, hb, hd⟩

/-- Reading 1, not taken: st. 2 only lifts the consent of all and allows what other laws allow. -/
def onlyDispensation : Norm Plan SetUp :=
  { majorityMay with deontic := .permission fun p c => c = true ∧ ∀ d, twoThirds.deontic = .duty d → d p c }

theorem no_collision_if_only_dispensation (p : Plan) : ¬ Collide onlyDispensation twoThirds p := by
  intro ⟨_, _, _, ha, hn⟩
  exact hn (ha.2 _ rfl)

/-- Reading 2, not taken: the limits of ownership make the permission give way to other laws. -/
theorem settled_if_ownership_limits_yield : Settled twoThirds { majorityMay with yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o vlasništvu i drugim stvarnim pravima" } := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, by decide⟩⟩, fun β hp => ?_⟩
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior => exact hp.2 ⟨rfl, by decide⟩
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Reading 5, left open: the clause for special laws gives way to the state law, which then prevails. -/
theorem settled_if_special_law_clause : Settled twoThirds { majorityMay with yields := fun src => src.act = "Zakon o zaštiti ličnih podataka" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, fun β hp => ?_⟩
  cases β with
  | specialis => exact Jurisdiction.noConfusion hp.1
  | posterior => exact Jurisdiction.noConfusion hp.1
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Reading 3: as a task of regular management the cameras need more than half of the shares. -/
def regularMay : Norm Plan SetUp :=
  { source := propertyLaw "čl. 58 st. 1"
    scope := fun p => ¬ isImprovement.Holds p ∧ p.total < 2 * p.consent
    deontic := .permission fun _ c => c = true }

theorem conflict_if_regular_management (h : ¬ isImprovement.Holds witness) : GenuineConflict regularMay twoThirds :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨h, by decide⟩, twoThirds_applies ⟨by decide, rfl, rfl, rfl⟩ rfl,
    true, rfl, fun hd => absurd (hd rfl) (by decide)⟩, unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- Reading 4: the two duties can always be met together, by not setting up the cameras or, with the consent of all, by setting them up. -/
theorem no_clash_with_unanimity (p : Plan) : ¬ Collide allMust twoThirds p :=
  fun hc => hc.2.2 false ⟨fun h => Bool.noConfusion h, fun h => Bool.noConfusion h⟩

theorem unanimity_meets_both (p : Plan) (h : p.consent = p.total) : 2 * p.total ≤ 3 * p.consent := by omega

/-- The other half of reading 4, not taken: two thirds are also enough. -/
def twoThirdsSuffice : Norm Plan SetUp :=
  { source := dataLaw "čl. 57 st. 7"
    scope := fun p => dataScope p ∧ 2 * p.total ≤ 3 * p.consent
    deontic := .permission fun _ c => c = true }

/-- Owners of 70 of 100 shares agree and want everyone to pay. -/
def sharedCost : Plan := { witness with consent := 70, ownCost := false }

theorem conflict_if_two_thirds_suffice (h : isImprovement.Holds sharedCost) : GenuineConflict twoThirdsSuffice allMust := by
  refine ⟨sharedCost, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨by decide, rfl, rfl, rfl⟩, by decide⟩, ⟨h, fun e he => ?_⟩, true, rfl,
    fun hd => absurd (hd rfl) (by decide)⟩, unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩
  simp only [allMust, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro hx
  cases hx.2.2.1 with
  | inl h => exact Bool.noConfusion h
  | inr h => exact Bool.noConfusion h

/-- Čl. 107 st. 1 by the letter, not taken: an extraordinary task stands outside čl. 107, its st. 2 included. -/
def byTheLetter : Norm Plan SetUp :=
  { majorityMay with scope := fun p => majorityCase p ∧ p.extraordinary = false }

theorem no_collision_if_extraordinary_left_out (p : Plan) (h : p.extraordinary = true) : ¬ Collide byTheLetter twoThirds p :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2)

end BihLaw.Findings.Bih3930
