import BihLaw.Defeasible

/-!
# BIH-3377: every gathering held without notice must be broken up (HNK Zakon o javnom okupljanju čl. 11) vs only limits necessary in a democratic society (European Convention čl. 11, Covenant čl. 21)

Formalized in MH-2377. The result rests on one open term for each treaty. The treaty norms here are used by BIH-3378, BIH-3380 and BIH-3331 too.

**The cantonal law** (Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08):
* čl. 11: 'Policijska uprava će prekinuti javno okupljanje i zatražiti od učesnika da se raziđu ako javno okupljanje nije prijavljeno ili se održava protivno prijavi.' 'Će prekinuti' is an order; no danger is asked for. Danger is a ground of its own
  (čl. 10 st. 1 with čl. 16 st. 1 tač. 3).
* čl. 3 st. 1: notice 'mora stići … najkasnije 72 sata prije početka njegovog održavanja', with no shorter time for urgent cases. St. 2 frees seven usual kinds of gatherings from notice (rites, folk festivities, funerals, closed meetings …);
  a protest in the open is none of them.
* čl. 2 st. 1 covers 'organizovana' gatherings, protests among them. The witness has an organiser, so it is covered on every reading. The law has no rule on spontaneous gatherings.

**The Convention** (Bosnian translation of the Council of Europe), čl. 11 st. 1: 'Svako ima pravo na slobodu mirnog okupljanja'; st. 2: 'Ova prava neće biti ograničena izuzev na način propisan zakonom i koji je neohodan u demokratskom društvu u
interesu …' (listed aims). The Court's English text: 'No restrictions shall be placed on the exercise of these rights other than such as are prescribed by law and are necessary in a democratic society …'.
**The Covenant**, čl. 21: 'Vršenje ovog prava može samo da bude predmet ograničenja nametnutih u skladu sa zakonom, a koja su potrebna u jednom demokratskom društvu u interesu …'. The English text (United Nations Treaty Series, vol. 999, no. 14668): 'No restrictions may be placed on
the exercise of this right other than those imposed in conformity with the law and which are necessary in a democratic society …'. The translations say the same.

**Whom they bind.** Ustav BiH čl. II st. 6: 'svi sudovi, ustanove, organi vlasti, te organi kojima posredno rukovode entiteti ili koji djeluju unutar entiteta podvrgnuti su, odnosno primjenjuju ljudska prava i osnovne slobode na koje je ukazano u stavu 2'.
So the Convention tells the police department itself not to restrict the gathering without need. The Covenant is no part of st. 2; it stands in Aneks I (tač. 7), whose rights st. 4 secures without discrimination, and speaks of the right itself ('Priznaje se
pravo mirnog okupljanja'). That it binds the police directly is less certain, so it has a theorem of its own.

**The open term, or may the legislator draw the line?** Whether breaking up *this* gathering is necessary is for the courts, and the theorem supposes that it is not. A fixed rule is neither always enough nor never enough: the European Court accepts general
measures for defined situations (Guide on Article 11, 31 August 2026, § 79). So the pair is a conflict only in cases where the test fails, and there the cantonal order leaves the police no way to apply it. The other reading, that a limit laid down by a clear
law is enough by itself, is `no_collision_if_line_suffices`. The Guide speaks against it: enforcement of the rules on notice 'cannot become an end in itself' (§ 104); dispersal of a justified spontaneous demonstration 'solely because of the absence of
the requisite prior notice' may be disproportionate (§ 109, Bukta and Others v. Hungary); a law that 'admitted of no exceptions and left no room for a balancing exercise' was in breach (§ 111, Lashmankin and Others v. Russia). It also says that a missing notice
can be a legitimate ground of dispersal where nothing called for an immediate response (§ 110, Éva Molnár v. Hungary): hence the witness. The Guide was read by word search, the judgments were not.

**Left out of the situation type**: foreign organisers (Convention čl. 16; HNK čl. 12 asks them for an approval), members of the armed forces, police and administration (Convention čl. 11 st. 2, second sentence), and a state of emergency (Convention čl. 15,
Covenant čl. 4). They are other cases for both norms alike.
-/

namespace BihLaw.Findings.Bih3377

open BihLaw

/-- A gathering in a canton, organised by a private person or body from there. -/
structure Gathering where
  /-- 'mirno okupljanje': nobody is violent or calls for violence -/
  peaceful : Bool
  /-- of a kind the canton's law frees from notice -/
  exempt : Bool
  /-- how many hours before the start the notice was given; `none`: no notice -/
  notice : Option Nat
  /-- the notice is in due form ('uredno'), if need be after the police asked for what was missing -/
  complete : Bool
  /-- the notice explains why the ordinary time was not kept -/
  explained : Bool
  /-- held otherwise than notified -/
  contraryToNotice : Bool
  /-- a danger to people, property, order, health or the rights of others -/
  danger : Bool
  /-- a response to an event that would come too late if it waited for the time of notice -/
  immediate : Bool
  deriving Repr

/-- Whether the police stop it, by a ban before or by breaking it up. -/
abbrev Stopped := Bool

/-! ## The treaty norms -/

def conventionSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda",
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

def covenantSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima",
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)", article := "čl. 21" }

/-- `Holds`: stopping this gathering is necessary in a democratic society for an aim of čl. 11 st. 2. -/
def necessary : OpenTerm Gathering :=
  { term := "neohodan u demokratskom društvu", source := conventionSource "čl. 11 st. 2"
    decidedBy := "the police and the courts, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the article lists the aims and leaves the weighing of the restriction against them to the court" }

/-- The same test of the Covenant. -/
def necessaryCovenant : OpenTerm Gathering :=
  { term := "potrebna u jednom demokratskom društvu", source := covenantSource
    decidedBy := "the police and the courts of BiH; the Human Rights Committee gives its views"
    why := "the article lists the aims and leaves the weighing of the restriction against them to whoever applies it" }

/-- Convention čl. 11 (quoted above). Condition: a peaceful gathering. Exception: stopping it is necessary (st. 2). Compliant: the authority does not stop it. Priority over all other law: Ustav BiH čl. II st. 2, 'Ovi akti imaju prioritet nad svim ostalim zakonima.' -/
def freedom : Norm Gathering Stopped :=
  { source := conventionSource "čl. 11"
    scope := fun s => s.peaceful = true
    exceptions := [{ source := conventionSource "čl. 11 st. 2", holds := fun s => necessary.Holds s }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => c = false }

/-- Covenant čl. 21 (quoted above), built alike. The Constitution gives it no priority clause. -/
def freedomCovenant : Norm Gathering Stopped :=
  { source := covenantSource
    scope := fun s => s.peaceful = true
    exceptions := [{ source := covenantSource, holds := fun s => necessaryCovenant.Holds s }]
    deontic := .duty fun _ c => c = false }

/-- The reading not taken: a limit that a clear law lays down is within čl. 11 st. 2 by itself, whatever the case. -/
def freedomIfLineSuffices : Norm Gathering Stopped :=
  { freedom with exceptions := [{ source := conventionSource "čl. 11 st. 2", holds := fun _ => True }] }

theorem freedom_applies {s : Gathering} (hp : s.peaceful = true) (h : ¬ necessary.Holds s) : freedom.applies s :=
  ⟨hp, fun e he => by rw [List.mem_singleton.1 he]; exact h⟩

theorem freedomCovenant_applies {s : Gathering} (hp : s.peaceful = true) (h : ¬ necessaryCovenant.Holds s) : freedomCovenant.applies s :=
  ⟨hp, fun e he => by rw [List.mem_singleton.1 he]; exact h⟩

/-! ## The cantonal norm -/

def hnkSource : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08", article := "čl. 11, čl. 3 st. 1 i 2" }

/-- Čl. 11 (quoted above). Conditions: a gathering that has to be notified (čl. 3 st. 2 frees some) and was not, or one held against the notice. A late notice is not counted as none. Compliant: the police break it up. -/
def breakUp : Norm Gathering Stopped :=
  { source := hnkSource
    scope := fun s => s.exempt = false ∧ (s.notice = none ∨ s.contraryToNotice = true)
    deontic := .duty fun _ c => c = true }

/-- Ten people stand silently before a town hall on the day of the event that moved them, called there by one of them; no notice, no danger. -/
def witness : Gathering :=
  { peaceful := true, exempt := false, notice := none, complete := false, explained := false, contraryToNotice := false, danger := false, immediate := true }

theorem breakUp_applies : breakUp.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩

/-- The witness in words: a decision becomes known in the morning; at noon ten people whom one of them called stand silently before the town hall in Mostar and block nobody. Notice was due 72 hours before. Čl. 11 has the police break it up. If that is not
necessary in a democratic society in this case, čl. 11 of the Convention forbids them to. No rule settles the pair: the norms are of two legal orders and neither yields. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict breakUp freedom :=
  ⟨witness, ⟨breakUp_applies, freedom_applies rfl h, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The same against the Covenant. -/
theorem conflict_covenant (h : ¬ necessaryCovenant.Holds witness) : GenuineConflict breakUp freedomCovenant :=
  ⟨witness, ⟨breakUp_applies, freedomCovenant_applies rfl h, fun _ hc => Bool.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The Convention is the norm to apply; that does not cure the cantonal order. -/
theorem convention_superior : PrevailsBy .superior freedom breakUp :=
  ⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩

/-! ## Controls -/

/-- If stopping it is necessary in the case, nothing collides, with any norm of any canton. -/
theorem no_collision_if_necessary (n : Norm Gathering Stopped) (s : Gathering) (h : necessary.Holds s) : ¬ Collide n freedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-- Nor if a clear line drawn by the legislator were enough by itself. -/
theorem no_collision_if_line_suffices (n : Norm Gathering Stopped) (s : Gathering) : ¬ Collide n freedomIfLineSuffices s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, trivial⟩

/-- Nor where the law frees the gathering from notice. -/
theorem no_collision_if_exempt (s : Gathering) (h : s.exempt = true) : ¬ Collide breakUp freedom s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.1)

/-- Nor where it was notified and is held as notified: the pair is about the missing notice alone. -/
theorem no_collision_if_notified (s : Gathering) (n : Nat) (h : s.notice = some n) (hk : s.contraryToNotice = false) : ¬ Collide breakUp freedom s := by
  intro hc
  rcases hc.1.1.2 with h' | h'
  · exact Option.noConfusion (h.symm.trans h')
  · exact Bool.noConfusion (hk.symm.trans h')

/-- The order does not depend on danger, nor on whether the event could wait. -/
theorem break_up_whatever_the_danger (s : Gathering) (d i : Bool) : breakUp.scope s ↔ breakUp.scope { s with danger := d, immediate := i } :=
  Iff.rfl

end BihLaw.Findings.Bih3377
