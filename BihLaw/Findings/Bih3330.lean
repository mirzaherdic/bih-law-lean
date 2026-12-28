import BihLaw.Defeasible

/-!
# BIH-3330: no peaceful assembly between 22.00 and 8.00 (TK Zakon o javnom okupljanju čl. 13a) vs everyone's freedom of peaceful assembly (European Convention čl. 11, Ustav BiH čl. II)

Formalized in MH-2659. The result rests on one open term.

**The cantonal law** (Službene novine Tuzlanskog kantona 1/12, 11/15), read whole:
* čl. 13a (inserted by 11/15): 'Mirno okupljanje se može održati u vremenu od 08,00 do 22,00 sata.'
* čl. 8 st. 1: a peaceful assembly is 'svako organizirano okupljanje građana, koje se održava radi javnog nenasilnog izražavanja političkih, socijalnih i drugih uvjerenja i interesa'; st. 2 adds the spontaneous one. Public events (čl. 29) and other
  forms (čl. 35) are separate kinds; čl. 34 and 37 apply čl. 16 to 28 to them, not čl. 13a.
* čl. 12 st. 2: parties, coalitions and candidates hold their assemblies 'sukladno odredbama Izbornog zakona Bosne i Hercegovine': an exception.
* No article excepts a place, a number of people, a silent assembly or a cause, or lets the police allow another time.

**'Može se održati … od … do' is read as a ban outside those hours**, an inference. Assembly is free already by čl. 1 st. 2, so the article says something only as a limit; the act that inserted it put it into the penal article too (čl. 38 st. 1 tač. b).
Against it: čl. 14 writes its bans 'ne smije se održati', the penal item speaks of an assembly held 'suprotno prijavi', and neither čl. 17 (grounds for a ban) nor čl. 26 (grounds for stopping) names the hours. If the article forbids nothing, nothing
collides (`no_collision_if_hours_forbid_nothing`).

**The Convention** (Bosnian translation of the Council of Europe), čl. 11 st. 1: 'Svako ima pravo na slobodu mirnog okupljanja i udruživanja s drugima'. St. 2: 'Ova prava neće biti ograničena izuzev na način propisan zakonom i koji je neohodan u
demokratskom društvu u interesu …' (listed aims), and lawful limits on the armed forces, the police and the administration are not forbidden. Čl. 15 allows derogation, čl. 16 limits on the political activity of foreigners; čl. 17 bars abuse.

**The Constitution of BiH**, čl. II st. 2: the rights of the Convention 'se direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju prioritet nad svim ostalim zakonima.' St. 3 i) lists the freedom of peaceful assembly.

**The open term.** Whether the ban is 'neohodan u demokratskom društvu' is for the courts; the theorem supposes that for the witness it is not. For the ban: quiet at night protects the rights of others, and a state may adopt general measures
(Lashmankin and Others v. Russia, 57818/09, § 434). Against it: by the same paragraph a general ban needs a real danger of disorder that milder measures cannot prevent; the ban on certain places failed because it was absolute and the case was not looked at
(§§ 436 to 442). The judgment did not decide on hours; it only quotes the Venice Commission (§ 316) and the OSCE guidelines (§ 317), which want assemblies at night looked at case by case.
-/

namespace BihLaw.Findings.Bih3330

open BihLaw

/-- The kinds of public gathering of the cantonal law. -/
inductive Kind where
  /-- 'organizirano okupljanje … radi javnog nenasilnog izražavanja … uvjerenja i interesa' (čl. 8 st. 1) -/
  | organisedAssembly
  /-- 'neorganizirano, spontano okupljanje' (čl. 8 st. 2) -/
  | spontaneousAssembly
  /-- 'javna priredba' (čl. 29) -/
  | publicEvent
  /-- 'drugi oblici okupljanja' (čl. 35) -/
  | otherForm
  deriving Repr, DecidableEq

/-- A gathering planned in the canton, at a suitable place (čl. 3, 13). -/
structure Gathering where
  kind : Kind
  /-- start, in minutes after midnight -/
  start : Nat
  /-- end, in minutes after the midnight before the start (over 1440: on the next day) -/
  finish : Nat
  /-- 'mirno okupljanje' of the Convention: no violence is intended -/
  peaceful : Bool
  /-- of a party, coalition or candidate under the election law (čl. 12 st. 2) -/
  underElectionLaw : Bool
  /-- political activity of foreigners (Convention čl. 16) -/
  foreignPolitical : Bool
  /-- the participants are members of the armed forces, the police or the state administration (Convention čl. 11 st. 2) -/
  stateService : Bool
  /-- measures derogating from the Convention in war or public danger (čl. 15) cover it -/
  derogation : Bool
  /-- it aims at destroying the rights of others (Convention čl. 17) -/
  abuse : Bool
  deriving Repr

/-- Whether the gathering is held as planned. -/
abbrev Held := Bool

/-- 'u vremenu od 08,00 do 22,00 sata': all of it lies between 480 and 1320 minutes after midnight. -/
def WithinHours (s : Gathering) : Prop := 480 ≤ s.start ∧ s.finish ≤ 1320

/-- 'Mirno okupljanje' of the cantonal law (čl. 8 st. 1 and 2). -/
def PeacefulAssembly (s : Gathering) : Prop :=
  s.peaceful = true ∧ (s.kind = .organisedAssembly ∨ s.kind = .spontaneousAssembly)

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Tuzlanskog kantona 1/12, 11/15", article }

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

def constitutionSource : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine",
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09", article := "čl. II st. 2, 3 tač. i" }

/-- `Holds`: forbidding this gathering for its hours is necessary in a democratic society for an aim of čl. 11 st. 2. -/
def necessary : OpenTerm Gathering :=
  { term := "neohodan u demokratskom društvu", source := conventionSource "čl. 11 st. 2"
    decidedBy := "the police and the courts, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the article lists the aims and leaves the weighing of the restriction against them to the court" }

/-- Čl. 13a (quoted above). Conditions: a peaceful assembly of čl. 8, some of it outside 8.00 to 22.00. Exception: assemblies under the election law (čl. 12 st. 2). Compliant: it is not held so. -/
def ban : Norm Gathering Held :=
  { source := tkSource "čl. 13a"
    scope := fun s => PeacefulAssembly s ∧ ¬ WithinHours s
    exceptions := [{ source := tkSource "čl. 12 st. 2", holds := fun s => s.underElectionLaw = true }]
    deontic := .duty fun _ c => c = false }

/-- Convention čl. 11 st. 1 (quoted above). Condition: a peaceful assembly; the hour is no condition. Exceptions: a necessary limit and the limits on the state service (čl. 11 st. 2), čl. 15, 16, 17. Allowed: to hold it.
Priority over all other law: Constitution čl. II st. 2. -/
def freedom : Norm Gathering Held :=
  { source := conventionSource "čl. 11"
    scope := fun s => s.peaceful = true
    exceptions := [
      { source := conventionSource "čl. 11 st. 2", holds := fun s => necessary.Holds s },
      { source := conventionSource "čl. 11 st. 2", holds := fun s => s.stateService = true },
      { source := conventionSource "čl. 15", holds := fun s => s.derogation = true },
      { source := conventionSource "čl. 16", holds := fun s => s.foreignPolitical = true },
      { source := conventionSource "čl. 17", holds := fun s => s.abuse = true }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .permission fun _ c => c = true }

/-- The same freedom as the Constitution secures it (čl. II st. 3 i), with the limits of the Convention, to which st. 3 refers ('prava i slobode iz stava 2. ovog člana'). -/
def constitutionalFreedom : Norm Gathering Held :=
  { freedom with source := constitutionSource, outranks := fun _ => False }

/-- An organised assembly from 22.30 to 23.00. -/
def witness : Gathering :=
  { kind := .organisedAssembly, start := 1350, finish := 1380, peaceful := true, underElectionLaw := false,
    foreignPolitical := false, stateService := false, derogation := false, abuse := false }

theorem ban_applies : ban.applies witness := by
  refine ⟨⟨⟨rfl, Or.inl rfl⟩, fun h => absurd h.2 (by decide)⟩, ?_⟩
  intro e he
  simp only [ban, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun hf => Bool.noConfusion hf

theorem freedom_applies (h : ¬ necessary.Holds witness) : freedom.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [freedom, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl
  · exact h
  all_goals exact fun hf => Bool.noConfusion hf

/-- The witness in words: thirty residents gave notice ten days before of a silent gathering with candles in an empty square in Tuzla, away from homes, from 22.30 to 23.00, the hour of the event they mark, to call for its investigation. They disturb nobody.
It expresses convictions in public without violence, so it is a peaceful assembly of čl. 8 st. 1, and čl. 13a does not let it be held at that hour. If that ban is not necessary in a democratic society in this case, čl. 11 of the Convention lets them hold it.
Cantonal law does not prevail over the Convention, and neither text yields. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict ban freedom :=
  ⟨witness, ⟨ban_applies, freedom_applies h, true, rfl, fun hc => Bool.noConfusion hc⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The same against the Constitution itself. -/
theorem conflict_constitution (h : ¬ necessary.Holds witness) : GenuineConflict ban constitutionalFreedom :=
  ⟨witness, ⟨ban_applies, freedom_applies h, true, rfl, fun hc => Bool.noConfusion hc⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The freedom is the norm to apply (Constitution čl. II st. 2, čl. III st. 3 b); that does not cure the ban. -/
theorem freedom_superior : PrevailsBy .superior freedom ban ∧ PrevailsBy .superior constitutionalFreedom ban :=
  ⟨⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩, ⟨Or.inr (Or.inl ⟨rfl, rfl, Or.inr (Or.inr ⟨_, rfl⟩)⟩), fun h => h⟩⟩

/-! ## Controls -/

/-- If the ban is necessary in a democratic society in the case, nothing collides there. -/
theorem no_collision_if_necessary (s : Gathering) (h : necessary.Holds s) : ¬ Collide ban freedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- An assembly between 8.00 and 22.00 meets no ban. -/
theorem no_collision_within_hours (s : Gathering) (h : WithinHours s) : ¬ Collide ban freedom s :=
  fun hc => hc.1.1.2 h

/-- The reading not taken: a clear line drawn by a law is enough by itself, whether or not it is necessary in the case. -/
def freedomIfLineSuffices : Norm Gathering Held :=
  { freedom with exceptions := [{ source := conventionSource "čl. 11 st. 2", holds := ban.scope }] }

theorem no_collision_if_line_suffices (s : Gathering) : ¬ Collide ban freedomIfLineSuffices s :=
  fun hc => not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, hc.1.1⟩ hc

/-- The reading not taken: čl. 13a only says when an assembly may be held and forbids nothing at other hours. -/
def hoursAsPermission : Norm Gathering Held :=
  { source := tkSource "čl. 13a"
    scope := fun s => PeacefulAssembly s ∧ WithinHours s
    deontic := .permission fun _ c => c = true }

theorem no_collision_if_hours_forbid_nothing (s : Gathering) : ¬ Collide hoursAsPermission freedom s :=
  fun hc => hc.2.2

/-- The reading not taken: čl. 5 st. 1 ('Samo ovim zakonom mogu se propisati ograničenja … koja su nužna u demokratskom društvu') is a condition of each limit of the law, not a statement about them. -/
def banIfArt5IsACondition : Norm Gathering Held :=
  { ban with scope := fun s => ban.scope s ∧ necessary.Holds s }

theorem no_collision_if_art5_is_a_condition (s : Gathering) : ¬ Collide banIfArt5IsACondition freedom s :=
  fun hc => no_collision_if_necessary s hc.1.1.2 ⟨⟨hc.1.1.1, hc.1.2⟩, hc.2⟩

end BihLaw.Findings.Bih3330
