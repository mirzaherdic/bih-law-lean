import BihLaw.Defeasible

/-!
# BIH-3902: no organisation in a company but a union or a works council (FBiH Zakon o privrednim društvima čl. 43, 371 tač. a) vs everyone's freedom of association (European Convention čl. 11, Ustav BiH čl. II st. 2)

Formalized in MH-2599. The result rests on one open term.

**The company law** (Službene novine Federacije BiH 81/15, 75/21):
* čl. 43 ('Zabrana nesindikalnih aktivnosti'): 'U društvu se ne mogu osnivati organizacije i provoditi aktivnosti koje nemaju karakter sindikata i sindikalnih aktivnosti, te vijeća zaposlenika u skladu sa Zakonom o radu i Zakonom o vijeću zaposlenika.'
* čl. 371 tač. a fines the 'lice koje … u društvu osnuje ili organizira osnivanje organizacija, ili provodi aktivnosti protivno odredbama člana 43.' with 50 to 20.000 KM.
* No article makes an exception, asks for a danger or a disturbance of work, or turns on the employer's will.

**The Convention** (Bosnian translation of the Council of Europe), čl. 11 st. 1: 'Svako ima pravo na slobodu mirnog okupljanja i udruživanja s drugima, uključujući i pravo osnivanja sindikata …'. The union is an example ('uključujući'), not the limit of the freedom. St. 2: 'Ova prava neće
biti ograničena izuzev na način propisan zakonom i koji je neohodan u demokratskom društvu u interesu …' (listed aims, among them 'zaštite prava sloboda drugih'); lawful restrictions on members of the armed forces, police and administration stay allowed.

**The Constitution of BiH** čl. II st. 2: the Convention's rights 'se direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju prioritet nad svim ostalim zakonima.'

**The open term.** Whether the ban is necessary for an aim of st. 2 in the case is for the courts; the theorem supposes it is not. If it is, or if a clear line drawn by a law were enough by itself, nothing collides (`no_collision_if_necessary`, `no_collision_if_line_suffices`). For the ban speaks that a company is the owners' and that work must not be
disturbed; the witness has the employer's consent and meets after work. No judgment on such a ban was read.

**'U društvu'** can mean 'among the company's people' or 'on its premises'. The witness is a case of both: the staff found the club at a meeting in the company's canteen. If the words meant only working time, the witness would fall outside (`no_collision_if_working_time_only`); the article does not say so.
If the heading limited the ban to what competes with unions or to politics, a hiking club would fall outside too (`no_collision_if_only_political`).
-/

namespace BihLaw.Findings.Bih3902

open BihLaw

/-- An organisation someone wants to found. -/
structure Founding where
  /-- 'u društvu': among the company's staff and on its premises -/
  inCompany : Bool
  /-- it has the character of a union, or is a works council -/
  unionOrCouncil : Bool
  /-- its aims are political -/
  political : Bool
  workingTime : Bool
  employerConsents : Bool
  /-- the founder is a member of the armed forces, the police or the state administration -/
  publicForce : Bool
  peaceful : Bool
  deriving Repr

/-- Whether the person founds it. -/
abbrev Founds := Bool

def companySource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o privrednim društvima", gazette := "Službene novine Federacije BiH 81/15, 75/21", article := "čl. 43, čl. 371 tač. a" }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

/-- `Holds`: forbidding this founding is necessary in a democratic society for an aim of čl. 11 st. 2. -/
def necessary : OpenTerm Founding :=
  { term := "neohodan u demokratskom društvu", source := conventionSource "čl. 11 st. 2"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the article lists the aims and leaves the weighing of the ban against them to the court" }

/-- Čl. 43 with čl. 371 tač. a (quoted above). Conditions: in a company, an organisation that is neither a union nor a works council. Compliant: it is not founded. -/
def ban : Norm Founding Founds :=
  { source := companySource
    enacted := 20151022
    scope := fun s => s.inCompany = true ∧ s.unionOrCouncil = false
    deontic := .duty fun _ c => c = false }

/-- Convention čl. 11 st. 1 (quoted above). Condition: a peaceful association. Exceptions of st. 2: a limit necessary in a democratic society; members of the armed forces, police and administration. Allowed: to found it. Priority over all other law:
Constitution čl. II st. 2. -/
def freedom : Norm Founding Founds :=
  { source := conventionSource "čl. 11"
    scope := fun s => s.peaceful = true
    exceptions := [
      { source := conventionSource "čl. 11 st. 2", holds := fun s => necessary.Holds s },
      { source := conventionSource "čl. 11 st. 2", holds := fun s => s.publicForce = true }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .permission fun _ c => c = true }

/-- Ten employees, with the employer's consent, found a hiking club of the staff in the canteen after work. -/
def hikingClub : Founding :=
  { inCompany := true, unionOrCouncil := false, political := false, workingTime := false, employerConsents := true, publicForce := false, peaceful := true }

theorem freedom_applies (h : ¬ necessary.Holds hikingClub) : freedom.applies hikingClub := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [freedom, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h
  · exact fun hf => Bool.noConfusion hf

/-- The witness in words: ten employees of a company found, with the employer's consent and after work, a hiking club of the staff in the canteen. It is no union and no works council, so čl. 43 forbids it and čl. 371 tač. a fines the founder. If the ban is not necessary in a democratic
society in this case, čl. 11 of the Convention lets them found it. The Federation's law does not prevail over the Convention, and neither text yields. -/
theorem conflict (h : ¬ necessary.Holds hikingClub) : GenuineConflict freedom ban :=
  ⟨hikingClub, ⟨freedom_applies h, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, true, rfl, fun hc => Bool.noConfusion hc⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The freedom is the norm to apply (Constitution čl. II st. 2); that does not cure the ban. -/
theorem freedom_superior : PrevailsBy .superior freedom ban :=
  ⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩

/-! ## Controls -/

theorem no_collision_if_necessary (s : Founding) (h : necessary.Holds s) : ¬ Collide freedom ban s :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_self _ _, h⟩

/-- The reading not taken: a clear line drawn by a law is enough by itself. -/
def freedomIfLineSuffices : Norm Founding Founds :=
  { freedom with exceptions := [{ source := conventionSource "čl. 11 st. 2", holds := ban.scope }] }

theorem no_collision_if_line_suffices (s : Founding) : ¬ Collide freedomIfLineSuffices ban s :=
  fun hc => not_collide_of_defeated_left ⟨_, List.mem_cons_self _ _, hc.2.1.1⟩ hc

/-- The reading not taken: the ban holds in working time only. -/
def banWorkingTime : Norm Founding Founds := { ban with scope := fun s => ban.scope s ∧ s.workingTime = true }

theorem no_collision_if_working_time_only : ¬ Collide freedom banWorkingTime hikingClub :=
  fun hc => Bool.noConfusion hc.2.1.1.2

/-- The reading not taken: the ban is aimed at political organisations only. -/
def banPolitical : Norm Founding Founds := { ban with scope := fun s => ban.scope s ∧ s.political = true }

theorem no_collision_if_only_political : ¬ Collide freedom banPolitical hikingClub :=
  fun hc => Bool.noConfusion hc.2.1.1.2

end BihLaw.Findings.Bih3902
