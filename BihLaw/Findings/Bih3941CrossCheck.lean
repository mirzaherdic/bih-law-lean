import BihLaw.Defeasible

/-!
# BIH-3941, second formalization (MH-2637)

Written from the claim and the articles alone. The RS law on the execution of sanctions lets a prison guard enter and search
another person's home without a court order to catch an escaped prisoner (čl. 183 st. 2). A prisoner is also a person who
serves a prison sentence imposed in misdemeanour proceedings (čl. 11 st. 1 tač. 3, čl. 199 st. 1). The Constitution allows
a search without a court decision only to catch the perpetrator of a criminal offence or to save people and property (čl. 24
st. 3).

Escape is a criminal offence only with force or a threat of a direct attack on life or body (Krivični zakonik Republike
Srpske čl. 344), so a prisoner who merely walks away or does not return on time (čl. 184 st. 3) does not become the
perpetrator of one by escaping. The norms are of different rank, so dates decide nothing and `enacted` is left out.
-/

namespace BihLaw.Findings.Bih3941CrossCheck

/-- The proceedings in which the prison sentence was imposed (čl. 11 st. 1 tač. 3: 'u krivičnom ili prekršajnom postupku'). -/
inductive Proceedings where
  | criminal
  | misdemeanour
  deriving Repr, DecidableEq

/-- A member of the prison security service at another person's home or other premises. -/
structure Situation where
  /-- The person sought serves a prison sentence and has escaped ('odbjegli zatvorenik'; čl. 184 st. 3). -/
  escapedPrisoner : Bool
  sentencedIn : Proceedings
  /-- The escape used force or a threat of a direct attack on life or body (Krivični zakonik čl. 344). -/
  escapedByForceOrThreat : Bool
  /-- The person sought has committed some other criminal offence. -/
  otherCriminalOffence : Bool
  /-- 'U cilju neposrednog hvatanja odbjeglog lica' -/
  immediateCapture : Bool
  /-- A search is needed to find and seize the person ('po potrebi'; 'neophodno'). -/
  searchNeeded : Bool
  /-- People or property have to be saved. -/
  rescueNeeded : Bool
  /-- A court has ordered the search. -/
  courtOrder : Bool
  /-- The holder agrees ('protiv volje njihovog držaoca' is not met). -/
  holderAgrees : Bool
  deriving Repr, DecidableEq

/-- The person sought is 'učinilac krivičnog djela'. -/
def Situation.soughtIsOffender (s : Situation) : Prop :=
  s.sentencedIn = .criminal ∨ s.escapedByForceOrThreat = true ∨ s.otherCriminalOffence = true

structure Conduct where
  entersAndSearches : Bool
  /-- 'u mjeri u kojoj je potrebno da se pronađe i liši slobode odbjegli zatvorenik' -/
  withinNeededExtent : Bool
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26"
    article := article }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05"
    article := article }

/-- Čl. 183 st. 2: "U cilju neposrednog hvatanja odbjeglog lica, pripadnik službe obezbjeđenja i bez naredbe nadležnog suda o
pretresanju, može ući u tuđi stan i ostale prostorije i po potrebi izvršiti pretres u mjeri u kojoj je potrebno da se pronađe
i liši slobode odbjegli zatvorenik." Čl. 11 st. 1 tač. 3: "zatvorenik je lice koje u kazneno-popravnoj ustanovi izdržava kaznu
zatvora po pravosnažnoj sudskoj odluci izrečenoj u krivičnom ili prekršajnom postupku". So the kind of proceedings is no
condition. Čl. 199 st. 1: "Kazna zatvora izrečena u prekršajnom postupku izvršava se prema odredbama ovog zakona, ako posebnim
zakonom nije drugačije određeno."; the misdemeanour law of Republika Srpska has no rule on the escape of a prisoner. -/
def guardMaySearch : Norm Situation Conduct :=
  { source := lawSource "čl. 183 st. 2"
    scope := fun s => s.escapedPrisoner = true ∧ s.immediateCapture = true ∧ s.searchNeeded = true
    deontic := .permission fun _ c => c.entersAndSearches = true ∧ c.withinNeededExtent = true }

/-- Čl. 24 st. 1: "Stan je nepovrediv."; st. 2: "Zakonom se može propisati da službeno lice na osnovu naloga suda može ući u
stan ili druge prostorije protiv volje njihovog držaoca i izvršiti pretres. Pretres se vrši u prisustvu dva svjedoka."; st. 3:
"Službeno lice može, pod uslovima utvrđenim zakonom, ući u tuđi stan ili druge prostorije i bez odluke suda izvršiti pretres
ako je to neophodno radi hvatanja učinioca krivičnog djela ili radi spasavanja ljudi i imovine." The two paragraphs are read
as the only ways into a home against its holder's will. The sentence on two witnesses is left out: it adds a duty and takes
none away. -/
def homeInviolable : Norm Situation Conduct :=
  { source := constitutionSource "čl. 24 st. 2, 3"
    scope := fun s => s.holderAgrees = false
    deontic := .duty fun s c => c.entersAndSearches = true →
      s.courtOrder = true ∨ (s.searchNeeded = true ∧ s.soughtIsOffender) ∨ s.rescueNeeded = true }

/-- A person serving thirty days for a misdemeanour against public order does not return from leave and hides in a friend's
flat. They used no force, have committed no criminal offence and endanger nobody. The friend refuses entry; no court has
ordered a search. -/
def witness : Situation :=
  { escapedPrisoner := true, sentencedIn := .misdemeanour, escapedByForceOrThreat := false, otherCriminalOffence := false
    immediateCapture := true, searchNeeded := true, rescueNeeded := false, courtOrder := false, holderAgrees := false }

def search : Conduct := { entersAndSearches := true, withinNeededExtent := true }

theorem collision : Collide guardMaySearch homeInviolable witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl, search, ⟨rfl, rfl⟩, ?_⟩
  intro h
  rcases h rfl with h | ⟨_, h | h | h⟩ | h <;> cases h

/-- **BIH-3941.** The guard may enter the friend's flat and search it under the law; the Constitution forbids it without a court
order, as the person sought is not the perpetrator of a criminal offence and nobody has to be saved. The law ranks below the
Constitution, so no rule settles the collision. -/
theorem conflict : GenuineConflict guardMaySearch homeInviolable :=
  ⟨witness, collision, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails : Prevails homeInviolable guardMaySearch witness :=
  (superior_beats_posterior (a := homeInviolable) (b := guardMaySearch) rfl (by decide) (fun h => h) (fun h => h)
    collision.2.1 collision.1).2

/-- Control: for a prisoner sentenced in criminal proceedings the Constitution allows the same search, so nothing collides. -/
theorem no_collision_for_criminal_sentence (s : Situation) (h : s.sentencedIn = .criminal) :
    ¬ Collide guardMaySearch homeInviolable s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Or.inr (Or.inl ⟨ha.1.2.2, Or.inl h⟩)

/-- Control: nor does it for one who escaped by force or threat, which is a criminal offence. -/
theorem no_collision_for_forcible_escape (s : Situation) (h : s.escapedByForceOrThreat = true) :
    ¬ Collide guardMaySearch homeInviolable s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Or.inr (Or.inl ⟨ha.1.2.2, Or.inr (Or.inl h)⟩)

/-- Other reading: the decision that imposed the sentence, or the wanted notice of čl. 184 st. 6, stands for the court order
(`covers`). -/
def homeInviolableUnlessCovered (covers : Situation → Prop) : Norm Situation Conduct :=
  { homeInviolable with exceptions := [{ source := constitutionSource "čl. 24 st. 2", holds := covers }] }

/-- Control: where that were so, nothing would collide. The reading is not taken: st. 2 wants an order to enter and search, and
čl. 183 st. 2 itself says that there is none. -/
theorem no_genuine_conflict_if_sentence_is_order (covers : Situation → Prop) (s : Situation) (h : covers s) :
    ¬ GenuineConflictAt guardMaySearch (homeInviolableUnlessCovered covers) s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, h⟩)

end BihLaw.Findings.Bih3941CrossCheck
