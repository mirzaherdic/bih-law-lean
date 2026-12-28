import BihLaw.Defeasible

/-!
# BIH-3796 (cross-check, MH-2729)

The police of Republika Srpska must ban a peaceful assembly reported late (čl. 13 st. 1 tač. b); Convention čl. 11 and
Covenant čl. 21 allow only limits necessary in a democratic society.

Second formalization, written from the claim and the corpus text before the first module was opened. The method's module
`docs/method/conflicts.md` was read first, as the issue type requires; its general rules on such pairs shaped the model.
-/

namespace BihLaw.Findings.Bih3796CrossCheck

/-- A reported assembly. -/
structure Assembly where
  /-- An organised, peaceful gathering of several people to express convictions or interests in public (čl. 8 st. 1),
  in a place suitable for it (čl. 2, 3). -/
  peaceful : Bool
  /-- A meeting of a registered party, union or association in closed premises, which is not reported (čl. 11). -/
  exempt : Bool
  /-- Whole hours from the receipt of the report to the reported beginning. -/
  hoursBefore : Nat
  /-- The report has all that čl. 10 asks for ('uredno'). -/
  complete : Bool
  /-- It explains why it was not made in the ordinary time (čl. 9 st. 4). -/
  explained : Bool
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

/-- čl. 9 st. 4: 'Izuzetno od stava 2. ovog člana, iz naročito opravdanih razloga, prijava se može podnijeti najkasnije 48
sati prije početka održavanja mirnog okupljanja, uz obrazloženje neprijavljivanja u roku iz stava 2. ovog člana.' -/
def specialReasons : OpenTerm Assembly :=
  { term := "naročito opravdanih razloga"
    source := law "čl. 9 st. 4"
    decidedBy := "the Ministry of the Interior (organisational unit), on appeal the minister"
    why := "The law does not say which reasons are particularly justified." }

/-- Reported in time. Čl. 9 st. 2: 'najkasnije pet dana prije početka održavanja mirnog okupljanja' (120 hours); čl. 9
st. 4: up to 48 hours before, for particularly justified reasons **and** with an explanation. -/
def InTime (s : Assembly) : Prop :=
  120 ≤ s.hoursBefore ∨ (48 ≤ s.hoursBefore ∧ s.explained = true ∧ specialReasons.Holds s)

/-- Čl. 13 st. 1: 'Nadležni organ će rješenjem zabraniti održavanje mirnog okupljanja, ako: … b) nije blagovremeno i uredno
prijavljen'. Conditions encoded: a peaceful assembly (čl. 8 st. 1) that has to be reported (čl. 9 st. 1; not čl. 11) and
whose report is not both in time and complete. Čl. 13 st. 2 wants the decision 'najkasnije 24 sata prije prijavljenog
početka', so only reports that leave these 24 hours are taken here (the rest is BIH-3801). -/
def order : Norm Assembly Conduct :=
  { source := law "čl. 13 st. 1 tač. b"
    enacted := 20081224
    scope := fun s => s.peaceful = true ∧ s.exempt = false ∧ 24 ≤ s.hoursBefore ∧ ¬ (InTime s ∧ s.complete = true)
    deontic := .duty fun _ c => c.ban = true }

/-- Convention čl. 11 st. 2: 'Ova prava neće biti ograničena izuzev na način propisan zakonom i koji je neohodan u
demokratskom društvu u interesu nacionalne sigurnosti ili javne sigurnosti, u cilju sprječavanja nereda ili zločina,
zaštite zdravlja ili morala ili zaštite prava sloboda drugih.' (Typo 'neohodan' in the corpus.) The test is taken whole,
with its aims: it holds in `s` when the ban of that assembly, for its late report alone, passes it. -/
def necessaryConvention : OpenTerm Assembly :=
  { term := "neohodan u demokratskom društvu"
    source := convention "čl. 11 st. 2"
    decidedBy := "the competent police body, then the courts; last the Constitutional Court of BiH and the European Court of Human Rights"
    why := "It weighs the aim of the limit against the freedom; the text gives no measure." }

/-- Covenant čl. 21: 'ograničenja nametnutih u skladu sa zakonom, a koja su potrebna u jednom demokratskom društvu u
interesu nacionalne sigurnosti, javne sigurnosti, javnog reda ili radi zaštite javnog zdravlja ili morala ili prava i
sloboda drugih lica.' -/
def necessaryCovenant : OpenTerm Assembly :=
  { term := "potrebna u jednom demokratskom društvu"
    source := covenant "čl. 21"
    decidedBy := "the competent police body, then the courts; last the Constitutional Court of BiH"
    why := "It weighs the aim of the limit against the freedom; the text gives no measure." }

/-- The Convention's own exceptions: the test of čl. 11 st. 2, its second sentence (armed forces, police, state
administration), čl. 15, 16 and 17. The ban is always 'propisan zakonom' (čl. 13). -/
def conventionExceptions : List (Exception Assembly) :=
  [ { source := convention "čl. 11 st. 2", holds := fun s => necessaryConvention.Holds s },
    { source := convention "čl. 11 st. 2", holds := fun s => s.serviceMembers = true },
    { source := convention "čl. 15 st. 1", holds := fun s => s.derogation = true },
    { source := convention "čl. 16", holds := fun s => s.foreigners = true },
    { source := convention "čl. 17", holds := fun s => s.abuse = true } ]

/-- The Covenant's: the test of čl. 21, čl. 4 and čl. 5 st. 1. -/
def covenantExceptions : List (Exception Assembly) :=
  [ { source := covenant "čl. 21", holds := fun s => necessaryCovenant.Holds s },
    { source := covenant "čl. 4 st. 1", holds := fun s => s.derogation = true },
    { source := covenant "čl. 5 st. 1", holds := fun s => s.abuse = true } ]

/-- Convention čl. 11 st. 1: 'Svako ima pravo na slobodu mirnog okupljanja … s drugima'. Ustav BiH čl. II st. 2: these
rights 'se direktno primjenjuju u Bosni i Hercegovini' and have 'prioritet nad svim ostalim zakonima' (`outranks`);
st. 6 binds the authorities of the entities. So the police may not ban a peaceful assembly unless an exception holds. -/
def freedomConvention : Norm Assembly Conduct :=
  { source := convention "čl. 11"
    scope := fun s => s.peaceful = true
    exceptions := conventionExceptions
    outranks := fun src => src.rank = .law
    deontic := .duty fun _ c => c.ban = false }

/-- Covenant čl. 21: 'Priznaje se pravo mirnog okupljanja.' Aneks I tač. 7 of the BiH Constitution lists the Covenant.
No clause read ranks it above an entity law, so `outranks` stays empty. -/
def freedomCovenant : Norm Assembly Conduct :=
  { source := covenant "čl. 21"
    scope := fun s => s.peaceful = true
    exceptions := covenantExceptions
    deontic := .duty fun _ c => c.ban = false }

/-- A peaceful protest, its report complete, received three days before the beginning with no explanation of the delay;
it endangers nobody and no other ground of čl. 13 st. 1 is met. -/
def witness : Assembly :=
  { peaceful := true, exempt := false, hoursBefore := 72, complete := true, explained := false
    serviceMembers := false, foreigners := false, derogation := false, abuse := false }

theorem order_applies : order.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [order, InTime, witness])

theorem convention_applies (h : ¬ necessaryConvention.Holds witness) : freedomConvention.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [freedomConvention, conventionExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl
  · exact h
  all_goals simp [witness]

theorem covenant_applies (h : ¬ necessaryCovenant.Holds witness) : freedomCovenant.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [freedomCovenant, covenantExceptions, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact h
  all_goals simp [witness]

/-- The witness is reported 72 hours before it begins: too late for the five days, and without the explanation the
48 hours of čl. 9 st. 4 need. So čl. 13 st. 1 tač. b orders the ban. It is a peaceful assembly, so Convention čl. 11
protects it. **If** the ban for the late report alone is not 'neophodan u demokratskom društvu', the law orders what the
Convention forbids. The norms belong to different legal orders and neither yields. -/
theorem conflict (h : ¬ necessaryConvention.Holds witness) : GenuineConflict order freedomConvention :=
  ⟨witness, ⟨order_applies, convention_applies h, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (by simp [order, law, freedomConvention, convention]) id id⟩

/-- The same assembly against the Covenant, on the same kind of hypothesis. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds witness) : GenuineConflict order freedomCovenant :=
  ⟨witness, ⟨order_applies, covenant_applies h, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (by simp [order, law, freedomCovenant, covenant]) id id⟩

/-- Control: where the test is met nothing collides with the Convention. -/
theorem no_collision_if_necessary (s : Assembly) (h : necessaryConvention.Holds s) :
    ¬ Collide order freedomConvention s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- Control: the same for the Covenant. -/
theorem no_collision_if_necessary_covenant (s : Assembly) (h : necessaryCovenant.Holds s) :
    ¬ Collide order freedomCovenant s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- A reading not taken: a clear general line on the time of the report is a permitted limit by itself. -/
def freedomIfClearLineEnough : Norm Assembly Conduct :=
  { freedomConvention with
    exceptions := { source := convention "čl. 11 st. 2", holds := order.scope } :: conventionExceptions }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_clear_line_enough (s : Assembly) : ¬ Collide order freedomIfClearLineEnough s :=
  fun hc => hc.2.1.2 _ (List.mem_cons_self _ _) hc.1.1

end BihLaw.Findings.Bih3796CrossCheck
