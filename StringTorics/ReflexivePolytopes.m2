ReflexivePolytope = new Type of HashTable
ReflexivePolytope.synonym = "reflexive polytope"
ReflexivePolytope.GlobalAssignHook = globalAssignFunction
ReflexivePolytope.GlobalReleaseHook = globalReleaseFunction
expression ReflexivePolytope := X -> if hasAttribute (X, ReverseDictionary) 
    then expression getAttribute (X, ReverseDictionary) else 
    (describe X)#0
describe ReflexivePolytope := X -> Describe (expression ReflexivePolytope) (
    expression X#"vertices")
net ReflexivePolytope := X -> net expression X

-- A ReflexivePolytope Q has the keys "vertices" (the vertices of Q, in the order used for
-- vertex indices), "facetNormals" (the primitive inward facet normals u_k of Q, in the order
-- used for facet indices: Q = {x | <u_k, x> >= -1 for all k}, so these are the vertices of the
-- polar of Q), and "id"; everything else is computed on demand and stored in Q.cache.
-- (For a canonical, not necessarily reflexive, polytope the facet heights b_k in
-- <u_k, x> >= -b_k would be determined by the vertices and the facet normals, so would go in
-- the cache.  For a ReflexivePolytope they are all 1.)
-- latticePoints Q: first the vertices, then the other lattice points, sorted by the dimension
-- of their minimal face, then lexicographically (so the origin comes last); see computeFaceData.

-- The fields written by dump and read by reflexivePolytope String (all are required)
ReflexivePolytopeFields = {
    "vertices" => {value, toString, List},
    "facetNormals" => {value, toString, List},
    "id" => {value, toString, ZZ}
    }

-- The cache fields written by dump (those that are present in Q.cache), and read back by
-- reflexivePolytope String
ReflexivePolytopeCache = {
    "latticePoints" => {value, toString, List},
    "faceDimensions" => {value, toString, List},
    "minimalFaces" => {value, toString, List},
    "favorable" => {value, toString, Boolean},
    "h11" => {value, toString, ZZ},
    "h21" => {value, toString, ZZ},
    "basisIndices" => {value, toString, List}, -- is this only valid for Batyrev CY's?
    "glsm" => {value, toString, List},
    "annotatedFaces" => {value, toString, List},
    "automorphisms" => {value, toString, List},
    "autPermutations" => {value, toString, List},
    "allFRVTs" => {value, toString, Boolean},
    "allFRSTs" => {value, toString, Boolean},
    "ptriangulations" => {value, toString, List},
    "vtriangulations" => {value, toString, List}  -- simplicial fans which are not induced by the polytope
    }

reflexivePolytope = method(Options => {
        ID => null
        })

-- isReflexive Q: whether vertices Q and facetNormals Q are the vertices and the facet normals of
-- a reflexive polytope, every facet having height 1: checked exactly by reflexiveFaceLattice
-- (FaceData.m2).  Computes no lattice points, does not use Polyhedra, and does not change Q.cache.
isReflexive ReflexivePolytope := Boolean => {} >> opts -> Q ->
    not instance(reflexiveFaceLattice(vertices Q, facetNormals Q), String)


-- `reflexivePolytope` Polyhedron: the reflexive polytope P2 (a Polyhedra Polyhedron), made by the
-- List constructor from vertexList P2, so the vertices and facet normals are in the same order as
-- for reflexivePolytope(vertexList P2).  P2 is kept in the cache as "N polytope".
reflexivePolytope Polyhedron := ReflexivePolytope => opts -> P2 -> (
    Q := reflexivePolytope(vertexList P2, opts);
    Q.cache#"N polytope" = P2;
    Q
    )

dump ReflexivePolytope := String => {} >> opts -> (Q) -> (
    s1 := "ReflexiveData\n";
    strs := for field in ReflexivePolytopeFields list (
        k := field#0;
        writerFunction := field#1#1;
        if not Q#?k then error("expected key: "|k);
        "  " | k | ":" | writerFunction(Q#k) | "\n"
        );
    strs2 := for field in ReflexivePolytopeCache list (
        k := field#0;
        writerFunction := field#1#1;
        if not Q.cache#?k then continue;
        "  " | k | ":" | writerFunction(Q.cache#k) | "\n"
        );
    strs = join({s1}, strs, strs2);
    concatenate strs
    )

getKeyPair = method()
getKeyPair String := Sequence => str -> (
    str1 := replace("^ *", "", str);
    result := separate(" *: *", str1); -- separate at colon, ignoring white space around colon.
    if #result != 2 then error("expected a key and a value for "|str);
    toSequence result
    )

reflexivePolytope String := ReflexivePolytope => opts -> str -> (
    L := lines str;
    if L#0 != "ReflexiveData" then error ("string is not in proper format, received: "|L#0);
    fields := hashTable for i from 1 to #L-1 list getKeyPair L#i;
    -- First get the main elements (these are required!):
    required := for field in ReflexivePolytopeFields list (
        k := field#0;
        readFcn := field#1#0;
        if fields#?k then k => readFcn fields#k else error("expected key "|k)
        );
    Q1 := new ReflexivePolytope from prepend(symbol cache => new CacheTable, required);
    -- now read in the cache values
    for field in ReflexivePolytopeCache do (
        k := field#0;
        readFcn := field#1#0;
        if fields#?k then Q1.cache#k = readFcn fields#k;
        );
    Q1
    )

-- newReflexivePolytope(V, W, id): the ReflexivePolytope with vertices V and facet normals W
-- (the vertices of the polar), each in this order.  Not checked here (computeFaceData and
-- isWellDefined check them).  id: an integer, or null (meaning 0).
newReflexivePolytope = method()
newReflexivePolytope(List, List, Thing) := ReflexivePolytope => (V, W, id) -> (
    Q := new ReflexivePolytope from {
        symbol cache => new CacheTable,
        "vertices" => V,
        "facetNormals" => W,
        "id" => if id === null then 0 else id
        }
    )

-- `reflexivePolytope` List: the convex hull of a list of lattice points (lists of integers), which
-- may include points that are not vertices.  The vertices are sorted.  Does not use Polyhedra:
-- the vertices are computed as the polar of the polar.
reflexivePolytope List := ReflexivePolytope => opts -> pts -> (
    W := polarVerticesOfReflexive pts;
    V := polarVerticesOfReflexive W;
    newReflexivePolytope(V, W, opts.ID)
    )
-- `reflexivePolytope` Matrix: the columns are the lattice points.
reflexivePolytope Matrix := ReflexivePolytope => opts -> pts -> (
    if ring pts =!= ZZ then error "reflexivePolytope: expected a matrix over ZZ";
    reflexivePolytope(entries transpose pts, opts)
    )

-- `reflexivePolytope`(V, W): V is the list of the vertices of a reflexive polytope, and W the list
-- of the vertices of its polar, each in the order to be used (e.g. to match other computations).
-- Only the shapes are checked here; V and W are checked exactly when the face data is first
-- computed (computeFaceData, which calls reflexiveFaceData(V, W)).
reflexivePolytope(List, List) := ReflexivePolytope => opts -> (V, W) -> (
    fcn := "reflexivePolytope";
    if faceDataCheckPoints(V, fcn, "the vertices") != faceDataCheckPoints(W, fcn, "the polar vertices") then
        error(fcn, ": the vertices and the polar vertices have different lengths");
    newReflexivePolytope(V, W, opts.ID)
    )
-- `reflexivePolytope`(V, W), with V and W matrices over ZZ: the columns of V are the vertices of
-- the reflexive polytope, and the columns of W are the vertices of its polar dual (as above).
reflexivePolytope(Matrix, Matrix) := ReflexivePolytope => opts -> (V, W) -> (
    if ring V =!= ZZ or ring W =!= ZZ then error "reflexivePolytope: expected matrices over ZZ";
    reflexivePolytope(entries transpose V, entries transpose W, opts)
    )

-- cyPolytope: Deprecated
cyPolytope = method(Options => options reflexivePolytope)
cyPolytope List := ReflexivePolytope => opts -> vertices -> reflexivePolytope(vertices, opts)
cyPolytope Matrix := ReflexivePolytope => opts -> vertices -> reflexivePolytope(vertices, opts)
cyPolytope KSEntry := ReflexivePolytope => opts -> tope -> reflexivePolytope(tope, opts)
cyPolytope String := ReflexivePolytope => opts -> str -> reflexivePolytope(str, opts)

reflexivePolytope KSEntry := ReflexivePolytope => opts -> tope -> (
    -- KSEntry is a Kreuzer-Skarke polytope entry, returned from
    --   ReflexivePolytopesDB functions.  Its columns are the vertices of the polar of
    --   the reflexive polytope we want (sorted here).
    W := faceDataSort entries transpose matrix tope;
    V := polarVerticesOfReflexive W;
    newReflexivePolytope(V, W, label tope)
    )

vertices ReflexivePolytope := Q -> Q#"vertices"
-- facetNormals Q: the primitive inward facet normals of Q, i.e. the vertices of the polar of Q
facetNormals = method()
facetNormals ReflexivePolytope := List => Q -> Q#"facetNormals"

-- computeFaceData Q: computes the face data of Q with reflexiveFaceData (FaceData.m2), and
-- stores it in Q.cache, under the keys "latticePoints", "faceDimensions", "annotatedFaces",
-- "minimalFaces".
-- Some of these keys may already be set, e.g. when Q was read from a database string; these
-- values are kept, after checking that they agree with the newly computed ones.
-- The lattice points are: first the vertices (in the order vertices Q), then the others,
-- sorted by the dimension of their minimal face, then lexicographically.
faceDataKeys = {"latticePoints", "faceDimensions", "annotatedFaces", "minimalFaces"}
computeFaceData = method()
computeFaceData ReflexivePolytope := Q -> (
    if all(faceDataKeys, k -> Q.cache#?k) then return;
    H := reflexiveFaceData(vertices Q, facetNormals Q);
    for k in faceDataKeys do (
        if not Q.cache#?k then Q.cache#k = H#k
        else if Q.cache#k =!= H#k then
            error("computeFaceData: the cached value of \"" | k | "\" does not agree with the face data of the polytope");
        );
    )

-- reflexivePolytopeProblem(Q, checkCache): null if Q is well defined, otherwise a String
-- saying what is wrong.  Checks the input data of Q: Q has exactly the keys "vertices",
-- "facetNormals", "id" (and cache), the id is an integer, and the vertices and the facet normals
-- are those of a reflexive polytope (the facet normals being the vertices of its polar):
-- reflexiveFaceLattice(V, W) checks this exactly, without computing lattice points (see
-- "Checks" in FaceData.m2).  If checkCache
-- is true, also computes the face data, and compares it with the face data in Q.cache.
-- Q.cache is not changed.
reflexivePolytopeProblem = method()
reflexivePolytopeProblem(ReflexivePolytope, Boolean) := (Q, checkCache) -> (
    if set keys Q =!= set {symbol cache, "vertices", "facetNormals", "id"} then
        return "expected exactly the keys cache, \"vertices\", \"facetNormals\", \"id\"";
    if not instance(Q.cache, CacheTable) then return "expected Q.cache to be a CacheTable";
    if not instance(Q#"id", ZZ) then return "expected the id to be an integer";
    L := reflexiveFaceLattice(Q#"vertices", Q#"facetNormals");
    if instance(L, String) then return L;
    if checkCache then (
        H := reflexiveFaceData L;
        for k in faceDataKeys do
            if Q.cache#?k and Q.cache#k =!= H#k then return "the cached value of \"" | k | "\" is wrong";
        unchecked := select(keys Q.cache, k -> not member(k, faceDataKeys));
        if debugLevel > 0 and #unchecked > 0 then
            printerr("isWellDefined: cached data not checked (not implemented yet): ", toString unchecked);
        );
    null
    )

-- isWellDefined Q: whether the input data of Q is correct (see reflexivePolytopeProblem).
-- isWellDefined(Q, CachedData): also checks the cached data (only the face data, for now).
-- With debugLevel > 0, prints the reason when the answer is false.
reflexivePolytopeIsWellDefined = method()
reflexivePolytopeIsWellDefined(ReflexivePolytope, Boolean) := Boolean => (Q, checkCache) -> (
    msg := reflexivePolytopeProblem(Q, checkCache);
    if msg =!= null and debugLevel > 0 then printerr("isWellDefined: " | msg);
    msg === null
    )
isWellDefined ReflexivePolytope := Boolean => Q -> reflexivePolytopeIsWellDefined(Q, false)
isWellDefined(ReflexivePolytope, Symbol) := Boolean => (Q, which) -> (
    if which =!= CachedData then
        error("isWellDefined: expected the second argument to be CachedData, not ", toString which);
    reflexivePolytopeIsWellDefined(Q, true)
    )

latticePoints ReflexivePolytope := Q -> (
    if not Q.cache#?"latticePoints" then computeFaceData Q;
    Q.cache#"latticePoints"
    )

faceDimensions = method()
faceDimensions ReflexivePolytope := Q -> (
    if not Q.cache#?"faceDimensions" then computeFaceData Q;
    Q.cache#"faceDimensions"
    )

faceDimension = method()
faceDimension(ReflexivePolytope, ZZ) := ZZ => (Q, indx) -> (
    LPdims := faceDimensions Q;
    if indx < 0 or indx >= #LPdims then
        error "index of lattice point out of range";
    LPdims#indx
    )

dim ReflexivePolytope := ZZ => Q -> rank matrix vertices Q

rays ReflexivePolytope := List => { InteriorFacets => false } >> opts -> (Q -> (
    -- the lattice points are sorted in increasing face dimension (after the vertices), *always*
    LP := latticePoints Q;
    LPdim := faceDimensions Q;
    dimQ := LPdim#-1; -- this is the dimension of the face containing the origin.
    topdim := if opts.InteriorFacets then dimQ - 1 else dimQ - 2;
    topval := position(LPdim, a -> a > topdim);
    if topval === null then error "internal error: ReflexivePolytope is missing an interior vertex!";
    LP_{0..topval-1}
    --for i from 0 to #LP-1 list if LPdim#i <= topdim then LP#i else continue
    ))

polytope(ReflexivePolytope, String) := Polyhedron => (Q, which) -> (
    if not Q.cache#?"N polytope" then (
        Q.cache#"N polytope" = convexHull transpose matrix vertices Q;
        );
    P2 := Q.cache#"N polytope";
    if which === "N" then (
        P2
        )
    else if which === "M" then (
        if not Q.cache#?"M polytope" then (
            Q.cache#"M polytope" = polar P2;
            );
        Q.cache#"M polytope"
        )
    else
      error "expected second argument to be either \"M\" or \"N\""
    )
polytope ReflexivePolytope := Polyhedron => cyData -> polytope(cyData, "N")

-- polar Q: the vertices of polar Q are the facet normals of Q, in the same order, and vice versa.
-- The id of polar Q is 0.
polar ReflexivePolytope := ReflexivePolytope => Q -> newReflexivePolytope(facetNormals Q, vertices Q, null)

annotatedFaces ReflexivePolytope := Q -> (
    if not Q.cache#?"annotatedFaces" then computeFaceData Q;
    Q.cache#"annotatedFaces"
    )

findTwoFaceInteriorDivisors = method()
findTwoFaceInteriorDivisors ReflexivePolytope := List => Q -> (
    -- returns a list of:
    -- {i, {g, ind}}
    -- {i:nonfavorable divisor index, {g:genus of 2-face, ind:index of 2-face in annotatedFaces Q}}
    A := annotatedFaces Q;
    on1skeleton := set sort unique flatten for x in A list if x#0 <= 1 then x#2 else continue;
    A2 := positions(A, x -> x#0 == 2 and x#3 > 0 and x#4 > 0);
    flatten for a in A2 list (
        thisface := A#a; -- note thisface#2 is the list of all lattice point indices on this face.
                          --      thisface#4 is the genus of this face.
        nonfavs := sort toList(set thisface#2 - on1skeleton);
        for x in nonfavs list {x, {thisface#4, a}}
        )
    )

-- findUnimodularComplement(A, allowed)
--   A: d x n matrix over ZZ of rank d (columns: the rays); allowed: a list of column indices.
--   Returns a sorted list c of d indices in allowed with |det A_c| = index, where
--   index = [ZZ^d : lattice spanned by the columns of A], or null if there is none.
--   Why: if the rows of D are a ZZ-basis of the integer relations among the columns of A
--   (D = transpose syz A), then |det D_B| * index = |det A_c| for c = complement of B
--   (Gale duality).  So |det D_B| = 1 can be tested with d x d determinants.
--   Search: first pseudo-random d-subsets of allowed (a fixed linear congruential sequence,
--   so the answer is reproducible and M2's random state is not touched): at h11 = 491
--   about 1 in 150 of them works, while lex order needs ~500000 tries.  Then, if there
--   are not too many d-subsets, an exhaustive search, which also shows that none exists.
findUnimodularComplement = method()
findUnimodularComplement(Matrix, List) := (A, allowed) -> (
    d := numrows A;
    m := #allowed;
    if m < d then return null;
    S := smithNormalForm(A, ChangeMatrix => {false, false});
    idx := abs product(d, i -> S_(i,i));
    isGood := c -> abs det(A_c) == idx;
    x := 1;
    nextRandom := k -> (x = (1103515245 * x + 12345) % 2147483648; (x // 65536) % k);
    for t from 1 to 20000 do (
        c := {};
        while #c < d do (j := allowed#(nextRandom m); if not member(j, c) then c = append(c, j));
        if isGood c then return sort c;
        );
    if binomial(m, d) > 10^6 then error("findUnimodularComplement: no unimodular choice found in 20000 tries; ",
        binomial(m, d), " subsets is too many for an exhaustive search");
    for c in subsets(allowed, d) do if isGood c then return c;
    null
    )

-- TODO: fix this code.
--   what is a good choice of basis indices?
--   what is being done for non-favorable here?
-- todo: remove this version, once we make that we know how to avoid the problem
--   of assuming that the glsm charge matrix has an identity block in it.
-- Possible later modifications (2026-11-29):
--   (a) make the 20000 tries and the 10^6 exhaustive-search limit of findUnimodularComplement
--       options, through an exported computeGLSM(Q, Tries => ..., ExhaustiveLimit => ...,
--       Force => ...) (degrees is a Core method, so it can't take options); maybe also
--       Basis => B, a user-supplied basis (checked).
--   (b) optionally LLL-reduce the degrees: G' = U*G has no identity block on B, so store U and
--       convert wherever degree coordinates meet basis coordinates (gvInvariants, ...).
-- computeGLSM Q: sets "glsm", "basisIndices", "toricBasisIndices" in Q.cache, if "glsm" is not set yet.
computeGLSM = method()
computeGLSM ReflexivePolytope := Q -> (
    if Q.cache#?"glsm" then return;
    dimQ := dim Q;
    mLP := transpose matrix rays Q; -- the rays: lattice points not interior to facets (or Q)
    n := numcols mLP;
    nonfavsList := findTwoFaceInteriorDivisors Q;
    -- TODO: should nonfavsList be stashed into Q?
    nonfavs := for f in nonfavsList list f#0; -- list of indices of non-favorable divisors.
    rest := sort toList(set(0..n-1) - set nonfavs);
    -- want good = B with |det D_B| = 1 and nonfavs in B, where the rows of D are a ZZ-basis of
    -- the relations among the rays; find its complement comp (dimQ rays) instead.
    comp := findUnimodularComplement(mLP, rest);
    if comp === null then error("computeGLSM: no basis of the divisor class group contains all ",
        "the non-favorable divisors ", toString nonfavs, ", so basisIndices cannot be formed");
    good := sort toList(set rest - set comp) | nonfavs;
    H := hashTable nonfavsList;
    basind := flatten for i in good list if not H#?i then i else (
        g := H#i#0; -- genus of the 2-face
        for j from 0 to g list (i,j)
        );
    -- The GLSM is the ZZ-basis of the relations among the rays which is the identity on the
    -- columns good (it equals (D_good)^-1 * D, but that inverse can take 30 s at h11 = 200).
    -- Its row for b in good is the relation e_b + (y on the columns comp), where
    -- mLP_comp * y = - (ray b).  So we only need the dimQ x dimQ inverse of mLP_comp.
    -- y is integral since |det D_good| = 1 (lift gives an error otherwise).
    Y := entries lift(- (inverse sub(mLP_comp, QQ)) * sub(mLP_good, QQ), ZZ); -- row i: comp#i
    posGood := hashTable apply(#good, k -> good#k => k);
    posComp := hashTable apply(#comp, i -> comp#i => i);
    Q.cache#"basisIndices" = basind;
    Q.cache#"toricBasisIndices" = good;
    -- "glsm": the list of the degrees (columns of the GLSM) of the n toric divisors
    Q.cache#"glsm" = for j from 0 to n-1 list (
        if posGood#?j then for r from 0 to #good-1 list (if r == posGood#j then 1 else 0)
        else Y#(posComp#j)
        );
    )

degrees ReflexivePolytope := List => Q -> (
    if not Q.cache#?"glsm" then computeGLSM Q;
    Q.cache#"glsm"
    )

basisIndices = method()
basisIndices ReflexivePolytope := List => Q -> (
    if not Q.cache#?"basisIndices" then computeGLSM Q;
    Q.cache#"basisIndices"
    )

isFavorable ReflexivePolytope := Boolean => Q -> (
    if not Q.cache#?"favorable" then computeH11H21 Q;
    Q.cache#"favorable"
    )

-- computeH11H21 Q: Q of dimension 4.  Sets "h11", "h21", "favorable" in Q.cache, if not set yet.
computeH11H21 = method()
computeH11H21 ReflexivePolytope := Q -> (
    if Q.cache#?"h11" then return;
    if dim Q =!= 4 then
        error "Hodge numbers for a ReflexivePolytope are only implemented currently for dim=4";
    A := annotatedFaces Q; -- polytope on N side.
    A0 := for x in A list if x#0 == 0 then drop(x,1) else continue; -- annotatedFaces(0, P);
    A1 := for x in A list if x#0 == 1 then drop(x,1) else continue; -- annotatedFaces(1, P);
    A2 := for x in A list if x#0 == 2 then drop(x,1) else continue; -- annotatedFaces(2, P);
    A3 := for x in A list if x#0 == 3 then drop(x,1) else continue; -- annotatedFaces(3, P);
    npM := A/(x -> x#4)//sum + 1;
    npN := A/(x -> x#3)//sum; -- origin is included in the dim 4 face.
    -- points in facets (on M side) -- this is part of h21
    -- points in facets (on N side) -- this is part of h11
    facetInteriorsM := A0/(v -> v#3)//sum;
    facetInteriorsN := A3/(v -> v#2)//sum;
    -- points interior to 2-faces (times their genus) (on M-side)
    -- points interior to 2-faces (times their genus) (on N-side)
    twoFacesM := A1/(v -> v#2 * v#3)//sum;
    twoFacesN := A2/(v -> v#2 * v#3)//sum;
    -- now set the h11, h21.
    h11 := npN - 5 - facetInteriorsN + twoFacesN;
    h21 := npM - 5 - facetInteriorsM + twoFacesM;
    Q.cache#"h11" = h11;
    Q.cache#"h21" = h21;
    Q.cache#"favorable" = (twoFacesN == 0);
    )

hh(Sequence, ReflexivePolytope) := (pq, Q) -> (
    computeH11H21 Q;
    (p,q) := pq;
    if p > q then (p, q) = (q, p);
    if p == 0 then (
        if q == 3 or q == 0 then 1 else 0
        )
    else if p == 1 then (
        if q == 1 then Q.cache#"h11"
        else if q == 2 then Q.cache#"h21"
        else 0
        )
    else if p == 2 then (
        if q == 2 then Q.cache#"h11" else 0
        )
    else if p == 3 then (
        if q == 3 then 1
        else 0
        )
    )

------------------------------------
-- Isomorphisms and automorphisms --
------------------------------------
-- latticePolytopeData Q: the sequence (V, U, b) describing Q, as used by latticePolytopeAutomorphisms
-- and latticePolytopeIsomorphism (FaceData.m2): the vertices, the facet normals, and all b_k = 1.
latticePolytopeData = method()
latticePolytopeData ReflexivePolytope := Sequence => Q -> (
    W := facetNormals Q;
    (vertices Q, W, toList(#W : 1))
    )

-- isomorphism(Q, Q'): a lattice isomorphism from Q to Q', i.e. a matrix M in GL_d(ZZ) with M Q = Q'
-- (as Q and Q' are reflexive, there is no translation), or null if Q and Q' are not isomorphic.
-- All the isomorphisms are M * A, for A in automorphisms Q.  The options (of the Core method) are ignored.
isomorphism(ReflexivePolytope, ReflexivePolytope) := opts -> (Q, Q') -> (
    H := latticePolytopeIsomorphism(latticePolytopeData Q, latticePolytopeData Q');
    if H === null then null else H#"matrix"
    )

isIsomorphic(ReflexivePolytope, ReflexivePolytope) := Boolean => opts -> (Q, Q') -> (
    isomorphism(Q, Q') =!= null
    )

-- automorphismData Q: the automorphism group of Q, from latticePolytopeAutomorphisms (FaceData.m2),
-- using the vertices and the polar vertices of Q in their orders.  Not cached; instead this sets
-- "automorphismGenerators" (matrices, as lists of rows) and "automorphismGroupOrder" in Q.cache.
automorphismData = method()
automorphismData ReflexivePolytope := HashTable => Q -> (
    H := latticePolytopeAutomorphisms latticePolytopeData Q;
    -- Q is reflexive, so each automorphism fixes the origin: x |-> M x
    Q.cache#"automorphismGenerators" = apply(H#"generators", g -> entries first automorphismMatrix(H, g));
    Q.cache#"automorphismGroupOrder" = H#"order";
    H
    )

-- The default for the option Limit of automorphisms and automorphismsAsPermutations: these give
-- an error if the automorphism group has larger order (use automorphismGroupGenerators and
-- automorphismGroupOrder for large groups).  The largest automorphism group of a reflexive
-- polytope of dimension 4 has order 1152.
automorphismLimitDefault = 10000

-- computeAutomorphismMatrices(Q, Limit => n): sets "automorphisms" in Q.cache (the sorted list of
-- the matrices, as lists of rows), if not already there.  Gives an error if the order of the group
-- is larger than n.
computeAutomorphismMatrices = method(Options => {Limit => automorphismLimitDefault})
computeAutomorphismMatrices ReflexivePolytope := opts -> Q -> (
    H := null; -- the group is computed at most once here
    n := if Q.cache#?"automorphismGroupOrder" then Q.cache#"automorphismGroupOrder"
         else if Q.cache#?"automorphisms" then #Q.cache#"automorphisms"
         else (H = automorphismData Q; H#"order");
    if n > opts.Limit then error("the automorphism group has order ", n, ", larger than Limit => ", opts.Limit,
        "; use automorphismGroupGenerators and automorphismGroupOrder, or a larger Limit (e.g. Limit => infinity)");
    if not Q.cache#?"automorphisms" then (
        if H === null then H = automorphismData Q;
        -- (faceDataSort: sort is quadratic on nearly sorted lists, see FaceData.m2)
        Q.cache#"automorphisms" = faceDataSort apply(allAutomorphisms H, g -> entries first automorphismMatrix(H, g));
        );
    )

-- computeAutomorphisms(Q, Limit => n): sets "automorphisms" and "autPermutations" (the same
-- automorphisms, as permutations of the indices of rays Q) in Q.cache, if not already there.
computeAutomorphisms = method(Options => {Limit => automorphismLimitDefault})
computeAutomorphisms ReflexivePolytope := opts -> Q -> (
    computeAutomorphismMatrices(Q, Limit => opts.Limit);
    if not Q.cache#?"autPermutations" then (
        R := rays Q;
        RM := transpose matrix R;
        rayIndex := hashTable apply(#R, i -> R#i => i);
        Q.cache#"autPermutations" = apply(Q.cache#"automorphisms", g ->
            apply(entries transpose(matrix g * RM), v -> rayIndex#v));
        );
    )

-- automorphisms Q: the automorphisms, as a sorted list of matrices.  Q.cache#"automorphisms" has
-- them as lists of rows (that is what dump writes); the Matrix objects are cached (not dumped)
-- under "automorphismMatrices".
automorphisms ReflexivePolytope := {Limit => automorphismLimitDefault} >> opts -> Q -> (
    computeAutomorphismMatrices(Q, Limit => opts.Limit);
    Q.cache#"automorphismMatrices" ??= apply(Q.cache#"automorphisms", matrix)
    )

-- generators of the automorphism group of Q, as matrices.  Q.cache#"automorphismGenerators" has them
-- as lists of rows; the Matrix objects are cached under "automorphismGeneratorMatrices".
automorphismGroupGenerators = method()
automorphismGroupGenerators ReflexivePolytope := List => Q -> (
    if not Q.cache#?"automorphismGenerators" then automorphismData Q;
    Q.cache#"automorphismGeneratorMatrices" ??= apply(Q.cache#"automorphismGenerators", matrix)
    )

automorphismGroupOrder = method()
automorphismGroupOrder ReflexivePolytope := ZZ => Q -> (
    if Q.cache#?"automorphismGroupOrder" then Q.cache#"automorphismGroupOrder"
    else if Q.cache#?"automorphisms" then #Q.cache#"automorphisms"
    else (automorphismData Q)#"order"
    )

automorphismsAsPermutations = method(Options => true)
automorphismsAsPermutations ReflexivePolytope := {Limit => automorphismLimitDefault} >> opts -> Q -> (
    computeAutomorphisms(Q, Limit => opts.Limit);
    Q.cache#"autPermutations"
    )

-------------------------------
-- Triangulations -------------
-- Both point configurations --
-- and vector configurations --
-------------------------------
-- The two matrices for triangulations of Q.  Each is made once and kept in Q.cache, so that all
-- Triangulation objects on it share it (Triangulations stores per-matrix data, e.g. circuits and
-- the facets of conv(A) used by refinesFaceFan, with the matrix).  In both, column i is the i-th
-- nonzero lattice point of Q (Q's order: by face dimension, the origin last), so a list of cones
-- means the same on either matrix.
-- raysMatrix Q: the columns are rays Q (no points interior to facets): Batyrev triangulations
--   (fans refining the face fan: FRSTs).
-- allPointsMatrix Q: the columns are all nonzero lattice points: fans not refining the face fan.
--   The same Matrix object as raysMatrix Q when Q has no points interior to facets.
raysMatrix = method()
raysMatrix ReflexivePolytope := Matrix => Q -> (
    if not Q.cache#?"raysMatrix" then Q.cache#"raysMatrix" = transpose matrix rays Q;
    Q.cache#"raysMatrix"
    )

allPointsMatrix = method()
allPointsMatrix ReflexivePolytope := Matrix => Q -> (
    if not Q.cache#?"allPointsMatrix" then Q.cache#"allPointsMatrix" = (
        A := raysMatrix Q;
        P := rays(Q, InteriorFacets => true);
        if #P == numColumns A then A else transpose matrix P
        );
    Q.cache#"allPointsMatrix"
    )

computeFRVTs = method()
computeFRVTs ReflexivePolytope := Q -> (
    -- sets "ptriangulations", "vtriangulations" (these are the ones that are *not* in ptriangulations.
    -- also sets "allPtriangulations", "allVtriangulations"
    -- maybe: FRSTs, FRVTs
    --  where FRSTs are the fine regular star triangulations, that is, the triangulations of the
    --   point set given by the rays of Q.
    --  FRVTs: fine regular vector triangulations, that are not in the above list.
    -- If we have computed all triangulations, we also set allFRVTs to true.  If we have computed some,
    --  but are not sure if we have them all,we set it to false.  Not set at all: means we have not
    --  computed triangulations yet.
    if Q.cache#?"allFRVTs" and Q.cache#"allFRVTs" then return;
    -- these are currently all FINE, REGULAR triangulations.  TODO question: should we include non-fine
    -- triangulations too?
    -- TODO: maybe have a max number we stash?
    -- simplicialFans: all fine regular simplicial fans on the columns of A, sharing the matrix A;
    -- refinesFaceFan T: every cone of T lies in a facet of conv(A) = Q's N-polytope, i.e.
    -- T comes from a star triangulation of the points (an FRST).
    vtris := simplicialFans raysMatrix Q;
    H := partition(refinesFaceFan, vtris, {true, false});
    Q.cache#"vtriangulations" = sort for t in H#false list max t; -- might be zero of these
    if not Q.cache#?"allFRSTs" then (
        Q.cache#"ptriangulations" = sort for t in H#true list max t; -- there had better be at least one here.
        Q.cache#"allFRSTs" = true;
        ); -- TODO possibly: check that what is there is the same as what we have just computed?
    Q.cache#"allFRVTs" = true; -- currently, we have not coded the partial computation of these fans..
    )

computeFRSTs = method()
computeFRSTs ReflexivePolytope := Q -> (
    if Q.cache#?"allFRSTs" and Q.cache#"allFRSTs" then return;
    Ts := findAllFRSTs raysMatrix Q;
    Q.cache#"ptriangulations" = Ts;
    Q.cache#"allFRSTs" = true;
    );

findAllFRSTs ReflexivePolytope := List => Q -> (
    if not Q.cache#?"allFRSTs" then computeFRSTs Q;
    Q.cache#"ptriangulations"
    )

findAllFRVTs = method()
findAllFRVTs ReflexivePolytope := List => Q -> (
    if not Q.cache#?"allFRVTs" then computeFRVTs Q;
    Q.cache#"vtriangulations"
    )

-- findOneFRST Q: one fine regular star triangulation of rays Q (+ the origin), as a fan on
-- raysMatrix Q: a Triangulation whose maximal cones are lists of indices into rays Q.
findOneFRST = method()
findOneFRST ReflexivePolytope := Triangulation => Q -> oneStarTriangulation raysMatrix Q

restrictTriangulation = method()
restrictTriangulation(ZZ, ReflexivePolytope, List) := List => (d, Q, tri) -> (
    -- given Q, we use its annotated faces and the given triangulation, to
    -- write down the triangulation of the dim d-faces of the
    -- corresponding reflexive polytope in the N lattice side.
    -- (as a list of lists of d+1 elements)
    F := annotatedFaces Q;
    dfaces := for x in F list if x#0 =!= d then continue else x#2;
    sort unique flatten for td in dfaces list (
        a := set td; -- these are the indices we want.
        atri := sort unique for t in tri list (
            b := sort toList(a * set t);
            if #b == d+1 then b else continue
            );
        atri
        )
    )

normalizeByAutomorphisms = method()
normalizeByAutomorphisms(List, List) := (gPerms, T) -> (
    -- gPerms should be a list of permutations of 0..#rays-1, for a CYPolytoe Q.
    -- T should be a list of list of integer indices into the rays of Q.
    first sort for g in gPerms list (
        sort for t in T list sort g_t
        )
    )


-- TODO to get this running:
--  1. calabiYau needs to accept a ReflexivePolytope.
--  2. restrictTriangulation needs to work on (Q, tri).
--  3. rename `restrictTriangulation CalabiYauInToric`.   This gives more data, useful for intersection rings...
--  4. CalabiYauInToric needs: better way to get toricMoriConeCap
-- This function creates all the Batyrev CY's, not those coming from FRVTs
-- this function needs:
--   calabiYau(ReflexivePolytope, ...)
--   normalizeByAutomorphisms: doesn't use CYPolytope, so is fine as is.
--   restrictTriangulation
partitionFRSTsByDFaceEquivalence = method(Options => {Automorphisms => true})
partitionFRSTsByDFaceEquivalence(ZZ, ReflexivePolytope) := HashTable => opts -> (d, Q) -> (
    Ts := findAllFRSTs Q;
    gPerms := if opts.Automorphisms then 
                 automorphismsAsPermutations Q
              else 
                 {splice{0..#rays Q - 1}}; -- only the identity permutation
    f := if d < dim Q then 
             (tri -> normalizeByAutomorphisms(gPerms, restrictTriangulation(d, Q, tri)))
         else 
             (tri -> normalizeByAutomorphisms(gPerms, tri));
    partition(f, Ts)
    )

-- TODO: working on this.  Use partitionFRSTsByDFaceEquivalence above to help here.
makeCYs = method(Options => {Ring => null, PicardRing => null, NTFE => true, Automorphisms => true, Limit => infinity}) -- opts.Ring same as opts.PicardRing: ZZ[h11 variables].
findAllCYs = method(Options => options makeCYs)

makeCYs ReflexivePolytope :=
findAllCYs ReflexivePolytope := List => opts -> Q -> (
    if opts#PicardRing =!= null and opts#Ring =!= null then error "can't set both PicardRing, Ring, they are synonyms!";
    optsRing := if opts#PicardRing =!= null then opts#PicardRing else opts#Ring;
    
    RZ := if optsRing === null then (
        a := getSymbol "a";
        h11 := hh^(1,1) Q;
        ZZ[a_1 .. a_h11]
        )
    else (
        optsRing
        );
    H := partitionFRSTsByDFaceEquivalence(dim Q - 2, Q);
    count := 0;
    Xs := for k in sort keys H list (
        -- TODO: this is perhaps a good place to compute toricMoriConeCap...
        X := calabiYau(Q, H#k#0, Ring => RZ, ID => count); -- take the first one
        count = count+1;
        X);
    Xs
    )

-- Old generateTriangulations via bistellar flips moved to ScratchReflexivePolytopes.m2

computeBasics = method()
computeBasics ReflexivePolytope := Q -> (
    computeFaceData Q; -- lattice points, face dimensions, annotated faces
    computeGLSM Q;
    computeH11H21 Q;
    computeAutomorphisms Q;
    computeFRSTs Q; -- not FRVTs yet, that takes too long? TODO: which should be here?
    )

computePolytopeBasics = method()
computePolytopeBasics ReflexivePolytope := Q -> (
    computeFaceData Q; -- lattice points, face dimensions, annotated faces
    computeGLSM Q;
    computeH11H21 Q;
    --computeAutomorphisms Q;
    )

end--

restart
needsPackage "StringTorics"
ReflexivePolytope
topes = kreuzerSkarke 3;
A = matrix topes_40
P1 = convexHull A
P2 = polar P1
elapsedTime Q = reflexivePolytope(P2, ID => 40); -- .26 seconds. now .03 sec (as it doesn't get faces or lattice points...)
elapsedTime netList annotatedFaces Q
vertices Q
transpose matrix vertices Q
polytope(Q, "M")
polar Q
latticePoints Q
dump Q
reflexivePolytope oo
peek oo.cache
peek Q.cache
reflexivePolytope topes_55
