----- start of triangulations utility code -----------------------
-- note: these are not exported, to be used as private routines --
------------------------------------------------------------------
augmentWithOrigin = method()
augmentWithOrigin Matrix := (A) -> (
    -- A is a matrix over ZZ
    -- add column of 0's, then add in a first row of 1's.
    n := numColumns A;
    zeros := matrix {numRows A : {0}};
    ones := matrix {{(n+1) : 1}};
    ones || (A | zeros)
    )

augmentBack = (A) -> (
    -- A is a matrix over ZZ
    -- add in a last row of 1's.  Also add in one column of zeros
    n := numColumns A;
    zeros1 := matrix{numRows A : {0}};
    zeros0 := matrix {1+numRows A : {0}};
    ones := matrix {{n+1 : 1}};
    ((A | zeros1) || ones) --| zeros0
    )

readSageTriangulations = method()
readSageTriangulations String := (str) -> (
   --  "     [[array([0, 1, 2, 3]), array([0, 1, 3, 4]), array([1, 2, 3, 4]), array([2, 3, 4, 5]), array([2, 3, 5, 8]), array([2, 5, 6, 7]), array([2, 5, 7, 8]), array([0, 2, 3, 8]), array([0, 2, 6, 7]), array([0, 2, 7, 8]), array([0, 1, 4, 7]), array([0, 1, 6, 7]), array([0, 3, 4, 8]), array([0, 4, 7, 8]), array([1, 4, 6, 7]), array([4, 5, 6, 7]), array([3, 4, 5, 8]), array([4, 5, 7, 8]), array([0, 1, 2, 6]), array([1, 2, 4, 6]), array([2, 4, 5, 6])], [array([0, 1, 2, 3]), array([0, 1, 3, 4]), array([1, 2, 3, 5]), array([1, 3, 4, 5]), array([2, 3, 5, 8]), array([2, 5, 6, 7]), array([2, 5, 7, 8]), array([0, 2, 3, 8]), array([0, 2, 6, 7]), array([0, 2, 7, 8]), array([0, 1, 4, 7]), array([0, 1, 6, 7]), array([0, 3, 4, 8]), array([0, 4, 7, 8]), array([1, 4, 6, 7]), array([4, 5, 6, 7]), array([3, 4, 5, 8]), array([4, 5, 7, 8]), array([0, 1, 2, 6]), array([1, 2, 5, 6]), array([1, 4, 5, 6])], [array([0, 1, 2, 3]), array([0, 1, 3, 4]), array([1, 2, 3, 5]), array([1, 3, 4, 5]), array([2, 3, 5, 8]), array([2, 5, 6, 8]), array([5, 6, 7, 8]), array([0, 2, 3, 8]), array([0, 2, 6, 8]), array([0, 6, 7, 8]), array([0, 1, 4, 7]), array([0, 1, 6, 7]), array([0, 3, 4, 8]), array([0, 4, 7, 8]), array([1, 4, 6, 7]), array([4, 5, 6, 7]), array([3, 4, 5, 8]), array([4, 5, 7, 8]), array([0, 1, 2, 6]), array([1, 2, 5, 6]), array([1, 4, 5, 6])], [array([0, 1, 2, 3]), array([0, 1, 3, 4]), array([1, 2, 3, 4]), array([2, 3, 4, 5]), array([2, 3, 5, 8]), array([2, 5, 6, 8]), array([5, 6, 7, 8]), array([0, 2, 3, 8]), array([0, 2, 6, 8]), array([0, 6, 7, 8]), array([0, 1, 4, 7]), array([0, 1, 6, 7]), array([0, 3, 4, 8]), array([0, 4, 7, 8]), array([1, 4, 6, 7]), array([4, 5, 6, 7]), array([3, 4, 5, 8]), array([4, 5, 7, 8]), array([0, 1, 2, 6]), array([1, 2, 4, 6]), array([2, 4, 5, 6])], [array([0, 1, 2, 3]), array([0, 1, 3, 4]), array([1, 2, 3, 5]), array([1, 3, 4, 5]), array([2, 3, 5, 6]), array([3, 5, 6, 8]), array([5, 6, 7, 8]), array([0, 2, 3, 6]), array([0, 3, 6, 8]), array([0, 6, 7, 8]), array([0, 1, 4, 7]), array([0, 1, 6, 7]), array([0, 3, 4, 8]), array([0, 4, 7, 8]), array([1, 4, 6, 7]), array([4, 5, 6, 7]), array([3, 4, 5, 8]), array([4, 5, 7, 8]), array([0, 1, 2, 6]), array([1, 2, 5, 6]), array([1, 4, 5, 6])], [array([0, 1, 2, 5]), array([0, 1, 4, 5]), array([0, 2, 3, 5]), array([0, 3, 4, 5]), array([2, 3, 5, 8]), array([2, 5, 6, 8]), array([5, 6, 7, 8]), array([0, 2, 3, 8]), array([0, 2, 6, 8]), array([0, 6, 7, 8]), array([0, 1, 4, 7]), array([0, 1, 6, 7]), array([0, 3, 4, 8]), array([0, 4, 7, 8]), array([1, 4, 6, 7]), array([4, 5, 6, 7]), array([3, 4, 5, 8]), array([4, 5, 7, 8]), array([0, 1, 2, 6]), array([1, 2, 5, 6]), array([1, 4, 5, 6])], [array([0, 1, 2, 3]), array([0, 1, 3, 4]), array([1, 2, 3, 4]), array([2, 3, 4, 5]), array([2, 3, 5, 6]), array([3, 5, 6, 8]), array([5, 6, 7, 8]), array([0, 2, 3, 6]), array([0, 3, 6, 8]), array([0, 6, 7, 8]), array([0, 1, 4, 7]), array([0, 1, 6, 7]), array([0, 3, 4, 8]), array([0, 4, 7, 8]), array([1, 4, 6, 7]), array([4, 5, 6, 7]), array([3, 4, 5, 8]), array([4, 5, 7, 8]), array([0, 1, 2, 6]), array([1, 2, 4, 6]), array([2, 4, 5, 6])], [array([0, 1, 2, 4]), array([0, 2, 3, 5]), array([0, 2, 4, 5]), array([0, 3, 4, 5]), array([2, 3, 5, 8]), array([2, 5, 6, 7]), array([2, 5, 7, 8]), array([0, 2, 3, 8]), array([0, 2, 6, 7]), array([0, 2, 7, 8]), array([0, 1, 4, 7]), array([0, 1, 6, 7]), array([0, 3, 4, 8]), array([0, 4, 7, 8]), array([1, 4, 6, 7]), array([4, 5, 6, 7]), array([3, 4, 5, 8]), array([4, 5, 7, 8]), array([0, 1, 2, 6]), array([1, 2, 4, 6]), array([2, 4, 5, 6])], [array([0, 1, 2, 5]), array([0, 1, 4, 5]), array([0, 2, 3, 5]), array([0, 3, 4, 5]), array([2, 3, 5, 6]), array([3, 5, 6, 8]), array([5, 6, 7, 8]), array([0, 2, 3, 6]), array([0, 3, 6, 8]), array([0, 6, 7, 8]), array([0, 1, 4, 7]), array([0, 1, 6, 7]), array([0, 3, 4, 8]), array([0, 4, 7, 8]), array([1, 4, 6, 7]), array([4, 5, 6, 7]), array([3, 4, 5, 8]), array([4, 5, 7, 8]), array([0, 1, 2, 6]), array([1, 2, 5, 6]), array([1, 4, 5, 6])], [array([0, 1, 2, 5]), array([0, 1, 4, 5]), array([0, 2, 3, 5]), array([0, 3, 4, 5]), array([2, 3, 5, 8]), array([2, 5, 6, 7]), array([2, 5, 7, 8]), array([0, 2, 3, 8]), array([0, 2, 6, 7]), array([0, 2, 7, 8]), array([0, 1, 4, 7]), array([0, 1, 6, 7]), array([0, 3, 4, 8]), array([0, 4, 7, 8]), array([1, 4, 6, 7]), array([4, 5, 6, 7]), array([3, 4, 5, 8]), array([4, 5, 7, 8]), array([0, 1, 2, 6]), array([1, 2, 5, 6]), array([1, 4, 5, 6])], [array([0, 1, 2, 4]), array([0, 2, 3, 5]), array([0, 2, 4, 5]), array([0, 3, 4, 5]), array([2, 3, 5, 8]), array([2, 5, 6, 8]), array([5, 6, 7, 8]), array([0, 2, 3, 8]), array([0, 2, 6, 8]), array([0, 6, 7, 8]), array([0, 1, 4, 7]), array([0, 1, 6, 7]), array([0, 3, 4, 8]), array([0, 4, 7, 8]), array([1, 4, 6, 7]), array([4, 5, 6, 7]), array([3, 4, 5, 8]), array([4, 5, 7, 8]), array([0, 1, 2, 6]), array([1, 2, 4, 6]), array([2, 4, 5, 6])], [array([0, 1, 2, 4]), array([0, 2, 3, 5]), array([0, 2, 4, 5]), array([0, 3, 4, 5]), array([2, 3, 5, 6]), array([3, 5, 6, 8]), array([5, 6, 7, 8]), array([0, 2, 3, 6]), array([0, 3, 6, 8]), array([0, 6, 7, 8]), array([0, 1, 4, 7]), array([0, 1, 6, 7]), array([0, 3, 4, 8]), array([0, 4, 7, 8]), array([1, 4, 6, 7]), array([4, 5, 6, 7]), array([3, 4, 5, 8]), array([4, 5, 7, 8]), array([0, 1, 2, 6]), array([1, 2, 4, 6]), array([2, 4, 5, 6])]] "
    s1 := replace("array", "", str);
    s2 := replace("\\(", "", s1);    
    s3 := replace("\\)", "", s2);
    s4 := replace("\\[", "{", s3);
    s5 := replace("\\]", "}", s4);
    value s5
    )

sortTriangulation = method()
sortTriangulation List := (T) -> sort for t in T list sort t

matchNonZero = method()
matchNonZero(Matrix, Matrix) := (A,B) -> (
    eA := entries transpose A;
    Ah := hashTable for i from 0 to #eA-1 list (
        if all(eA#i, x -> x == 0) then continue else eA#i => i
        );
    eB := entries transpose B;
    Bh := hashTable for i from 0 to #eB-1 list (
        if all(eB#i, x -> x == 0) then continue else eB#i => i
        );
    if set keys Ah =!= set keys Bh then (
        error "non-zero columns are different";
        );
    AtoB := for e in eA list if Bh#?e then Bh#e else -1;
    BtoA := for e in eB list if Ah#?e then Ah#e else -1;
    (AtoB, BtoA)
    )

applyPermutation = method()
applyPermutation(List, ZZ) := (P, i) -> if i >= 0 and i < #P then P#i else -1
applyPermutation(List, List) := (P, L) -> sort for f in L list applyPermutation(P,f)
----- end of triangulations utility code -----------------------


-- also defined: 
--  (1) dim(P,f)
--  (2) genus(P,f)

-- functions from Polyhedra which we use here:
--   latticePoints P -- a different order than 'latticePoints P'
--   vertices P -- a different order than 'vertexList P' !
--   faces(d,P) -- only in faceDimensionHash
--   polar P -- used often
--   dim P -- used often

-- These are not exported yet...  They should appear elsewhere?
boundedLatticePoints = method(Options => {
        Bound => null,
        Limit => null,
        NodeLimit => 100000 -- set higher if you get an error.
        })
boundedLatticePoints(Matrix, Matrix) := Matrix => opts -> (A, b) -> (
    -- Input: A (m x n) represents a cone {x : Ax <= b} in RR^n, A, b, are integral
    -- Ouput: B (n x N) N is the number of lattice points, B is over ZZ.
    matrix map(ZZ, rawLatticePoints(raw A, raw b, opts.Bound, opts.Limit, opts.NodeLimit))
    )

normalizLatticePoints = method()
-- (A, b) represents the polytope Ax <= b, I believe (that is, we translate this to what normaliz uses.
normalizLatticePoints(Matrix, Matrix) := Matrix => (A, b) -> (
    matrix map(ZZ, rawLatticePointsNormaliz(raw A, raw b))
    )


-- coneInteriorLatticePoint A
--   A: m x n matrix over ZZ (or QQ); each ROW is an inequality A_i x <= 0
--     of the cone C = {x in RR^n | A x <= 0}.
--   Decides whether C is strictly feasible, i.e. whether there is x with
--   A x < 0 in every row (equivalently: C is full dimensional and A has no
--   zero row).  "Interior" here always means this: it depends on A, not just
--   on the set C.  E.g. for n = 0 and m > 0 the answer is false, although
--   C = RR^0 is open in RR^0.
--   Uses an LP (rawConeInteriorPoint, via glpk) in floating
--   point, then rounds, and verifies the answer exactly over ZZ.
--   Returns one of
--     {true,  v}  v in ZZ^n (a list), A v < 0 in every row.  If m > 0, then
--                 gcd(v) = 1; if m = 0, then v = 0 (and v = {} if n = 0).
--     {false, y}  y in ZZ^m (a list), y >= 0, y != 0, y^T A = 0 (Gordan
--                 certificate: no x has A x < 0).
--     {null,  r}  the LP's floating answer could not be made exact;
--                 r is the raw list {flag, tStar, ...} from rawConeInteriorPoint.
--   Only {true,_} and {false,_} are certified; {null,_} is a numerical failure.
-- For heft vectors: if degs are the degrees (a list of lists), then
--   coneInteriorLatticePoint matrix degs = {true, v} means -v is a heft vector.

-- private helpers (cilp: coneInteriorLatticePoint helper functions)
cilpExactInterior := (A, x, tStar) -> (
    -- A: matrix over ZZ, x: list of RR with A x <= -tStar, tStar > 0.
    -- With v = x/tStar, A v <= -1, so A round(s v) <= -s + |A_i|_1/2 < 0
    -- once s > max_i |A_i|_1/2 (ignoring floating error).
    v := apply(x, a -> a/tStar);
    B := 1 + (max apply(entries A, r -> sum(r, abs))) // 2;
    scales := join(toList(1 .. min(B, 20)), {B, 2*B, 4*B});
    for s in scales do (
        w := apply(v, a -> round(s*a));
        if all(flatten entries(A * transpose matrix{w}), a -> a < 0) then (
            g := gcd w;
            if debugLevel > 0 then
                << "-- coneInteriorLatticePoint: scale " << s << " (bound " << B << ")" << endl;
            return apply(w, a -> a // g)
            )
        );
    null)

cilpExactCertificate := (A, y) -> (
    -- A: m x n matrix over ZZ, y: list of RR, y >= 0, y^T A ~ 0.
    -- Returns z in ZZ^m, z >= 0, z != 0, z^T A == 0 exactly, or null.
    m := numRows A;
    isCert := z -> z =!= null and all(z, a -> a >= 0) and any(z, a -> a > 0)
                  and matrix{z} * A == 0;
    ymax := max y;
    if ymax <= 0 then return null;
    S := positions(y, a -> a > 1e-9 * ymax);
    expand := zS -> (
        h := hashTable apply(#S, i -> S#i => zS#i);
        apply(m, i -> if h#?i then h#i else 0));
    -- (a) the kernel of A_S^T is usually 1-dimensional (y is an LP vertex).
    K := syz transpose A^S;
    if numColumns K == 1 then (
        k := flatten entries K;
        if all(k, a -> a < 0) then k = - k;
        z := expand k;
        if isCert z then (g := gcd z; return apply(z, a -> a // g))
        );
    -- (b) otherwise, rationalize y_S directly.
    ymin := min apply(S, i -> y#i);
    for d from 1 to 1000 do (
        zS := apply(S, i -> round(d * y#i / ymin));
        z := expand zS;
        if isCert z then (g := gcd z; return apply(z, a -> a // g))
        );
    null)

coneInteriorLatticePoint = method()
coneInteriorLatticePoint Matrix := List => A -> (
    R := ring A;
    if R === QQ then (
        -- scale each row by a positive integer; this does not change the cone.
        A = matrix apply(entries A, r -> (
                d := lcm apply(r, a -> denominator a);
                apply(r, a -> lift(d*a, ZZ))))
        )
    else if R =!= ZZ then error "coneInteriorLatticePoint: expected a matrix over ZZ or QQ";
    m := numRows A;
    n := numColumns A;
    -- edge cases: (glpk aborts M2 on a 0-row problem)
    if m == 0 then return {true, toList(n : 0)};
    if n == 0 then return {false, {1} | toList(m-1 : 0)};
    resp := flatten entries map(RR, rawConeInteriorPoint raw A);
    tStar := resp#1;
    vec := drop(resp, 2);
    result := if resp#0 == 1 then (
        v := cilpExactInterior(A, vec, tStar);
        if v =!= null then {true, v}
        )
    else (
        y := cilpExactCertificate(A, vec);
        if y =!= null then {false, y}
        );
    if result === null then {null, resp} else result
    )

-- findHeft: TEMPORARY replacement of Core's findHeft (Macaulay2/m2/monoids.m2).
-- Loading StringTorics installs this method for (findHeft, List), replacing Core's;
-- ring creation (via Core's processHeft) and basis then use it too.
-- Same options, checks and quick cases as Core's version, but uses the LP in
-- coneInteriorLatticePoint instead of Fourier-Motzkin, which takes very long on
-- degree matrices of rank ~100 or more, and gives heft vectors with huge entries.
-- Falls back to Fourier-Motzkin only when the LP answer cannot be certified.
-- Plan: move this into Core.
-- TODO (when this moves into Core): add an option Strategy to findHeft:
--   Strategy => null (default): the LP, then Fourier-Motzkin if the LP is inconclusive (as now);
--   Strategy => "LP": the LP only; if it is inconclusive, give an ERROR, not null, since null
--     means "certified: there is no heft vector", and ring creation and basis rely on that;
--   Strategy => "FourierMotzkin": Core's old algorithm (to compare with, or reproduce, old hefts).
--   This can't be done here: the options of findHeft are fixed by Core's method(Options => ...),
--   so findHeft(degs, Strategy => ...) is rejected before this code runs.
findHeft List := opts -> degs -> (
    degrk := opts.DegreeRank;
    group := opts.DegreeGroup;
    if not isListOfListsOfIntegers degs   then error "findHeft: expected a list of lists of integers";
    if degrk === null then (
        if #degs > 0 then degrk = #degs#0 else error "findHeft: expected either a degree list or DegreeRank");
    if not instance(degrk, ZZ)            then error "findHeft: expected option DegreeRank to be an integer";
    if not all(degs, d -> #d === degrk)   then error("findHeft: expected all degrees to be of length ", degrk);
    ones := zeroTorsion(degrk, group);
    if group =!= null then degs = apply(degs, deg -> apply(#deg, i -> deg_i * ones_i));
    if #degs === 0 then return ones;
    if degrk === 0 then return null;
    if degrk === 1 then return if all(degs, d -> d#0 > 0) then {1} else if all(degs, d -> d#0 < 0) then {-1};
    if all(degs, d -> d#0 > 0) then return splice {  1, degrk-1:0 };
    if all(degs, d -> d#0 < 0) then return splice { -1, degrk-1:0 };
    -- we need v with d . v < 0 for every degree d; then -v is a heft vector.
    -- The torsion columns of degs are now zero, so the LP may put anything in
    -- those entries of v; set them to 0, then make the
    -- result primitive again.  It is nonzero: A v < 0 involves only the free entries.
    -- The LP code (rawConeInteriorPoint) needs entries that fit in a C int;
    -- if they don't, skip the LP and use Fourier-Motzkin.
    lpOK := all(degs, d -> all(d, a -> abs a < 2^31));
    if lpOK then (
        r := coneInteriorLatticePoint matrix degs;
        if r#0 === true then (
            hv := apply(r#1, ones, (a, o) -> - a * o);
            gv := gcd hv;
            return apply(hv, a -> a // gv));
        if r#0 === false then return null; -- certified: no heft vector exists
        );
    if debugLevel > 0 then
        << "-- findHeft: " << (if lpOK then "LP inconclusive" else "entries too large for the LP")
        << ", using Fourier-Motzkin" << endl;
    -- Only a heft vector that passes checkHeft is returned from here.  Failing the check
    -- (or no rays at all) is how Core's version says "no heft vector", but it is not a
    -- certificate: rawFourierMotzkin (normaliz, without BigInt) can return wrong extreme
    -- rays, e.g. for {{-2^40,1},{1,1},{3,2^35}}, which has the heft vector {0,1}.
    -- So we give an error instead of returning null.
    -- TODO: when rawFourierMotzkin computes with ConeProperty::BigInt, return null here again.
    heftvec := - sum entries map(ZZ, rawFourierMotzkin raw matrix degs);
    if heftvec =!= 0 then (
        if (g := gcd heftvec) > 1 then heftvec = apply(heftvec, h -> h // g);
        if checkHeft(degs, heftvec) then return heftvec);
    error("findHeft: could not decide whether a heft vector exists: ",
        if lpOK then "the linear program was inconclusive" else "the entries are too large for the linear program",
        ", and the Fourier-Motzkin result is not a heft vector (it may be wrong for large entries)"))

-- Our plan: stash into a Polyhedron, the information here
protect TCILatticePointList
protect TCIVertexList
protect TCIVertexMatrix
protect TCIFaceDimensionHash
protect TCIInteriorLatticeHash
protect TCILatticePointHash

vertexList = method()
vertexList Polyhedron := (cacheValue symbol TCIVertexList) (P -> (
    verts := vertices P;
    verts = try lift(verts,ZZ) else verts;
    --if liftable(verts,ZZ) then verts = lift(verts,ZZ);
    sort entries transpose verts
    ))

vertexMatrix = method()
vertexMatrix Polyhedron := (cacheValue symbol TCIVertexMatrix) (P -> (
    transpose matrix vertexList P
    ))

faceDimensionHash = method()
faceDimensionHash Polyhedron := (cacheValue symbol TCIFaceDimensionHash) ((P) -> (
    L := vertexList P;
    M := vertices P; -- different ordering, possibly, and also a matrix over QQ
    M = try lift(M,ZZ) else M;
    --if liftable(M,ZZ) then M = lift(M,ZZ);
    verticesQ := entries transpose M;
    vertexHash := hashTable for i from 0 to #L - 1 list (L#i => i);
    hashTable flatten for i from 0 to dim P list for f in faces(dim P-i,P) list (
        -- USING INFO FROM POLYHEDRA
        verts := first f;
        if #(last f) > 0 then error "expected a polytope, but received a polyhedron";
        newverts := sort for v in verticesQ_verts list vertexHash#v;
        newverts => i
        )
    ))

dim(Polyhedron, List) := (P,f) -> (faceDimensionHash P)#f

faceList = method()
faceList(ZZ,Polyhedron) := (dimF,P) -> (
    H := faceDimensionHash P;
    sort select(keys H, f -> H#f === dimF)
    )
faceList Polyhedron := P -> (
    H := faceDimensionHash P;
    (pairs H)/((k,v) -> (v,k))//sort/last
    )

dualFace = method()
dualFace(Polyhedron, List) := (P,f) -> (
    -- f is a sorted list of integer indices of the vertices, giving a face of P
    -- returns a face of 'polar P', as a list of integer indices of the vertices of 'polar P'
    V1 := vertexMatrix P;
    V2 := transpose vertexMatrix polar P;
    vp := V1_f;
    g := positions(entries (V2 * vp), 
        x -> all(x, x1 -> x1 == -1));
    assert(sort g === g);
    g
    )

-- pts is a list of lattice points in P, or a single lattice point.
-- returns the minimal face of P (as sorted list of vertex indices) containing pts
minimalFace = method()
minimalFace(Polyhedron, List) := (P, pts) -> (
    if all(pts, x -> instance(x,ZZ)) then pts = {pts};
    V2 := transpose vertexMatrix polar P;
    dualfaceverts := positions(entries (V2 * transpose matrix pts), 
        x -> all(x, x1 -> x1 == -1));
    dualFace(polar P, dualfaceverts)
    )

latticePointList = method()
latticePointList Polyhedron := (cacheValue symbol TCILatticePointList) (P -> (
    -- this reorders the lattice points via dimension of smallest face containing them
    Q := P; -- use Q for calling functions in Polyhedra, just for doc...
    lp := latticePoints Q;
    -- the following is our putative list of lattice points.
    L := sort for p in lp list flatten entries lift(p,ZZ);
    -- now we reorder this list, and set:
    --   TCILatticePointList
    --   TCILatticePointHash
    --   TCIInteriorLatticeHash
    L1 := sort for i from 0 to #L-1 list (
        f := minimalFace(P, L#i);
        {dim(P,f), L#i, f}
        );
    --L1 := sort for i from 0 to #L-1 list {faceDim(P,minimalFace(P,L#i)),L#i};
    L2 := L1/(x -> x#1); -- select the actual lattice point
    -- now set the hash tables:
    -- lattice point => index
    H0 := hashTable for i from 0 to #L2-1 list L2#i => i;
    P.cache.TCILatticePointHash = H0;
    -- face => interior lattice points
    H1 := partition(x -> last x, L1); -- partition on minimal face
    H2 := applyPairs(H1, (k,v) -> (k,v/(v1 -> H0#(v1#1))));
    P.cache.TCIInteriorLatticeHash = H2;
    L2
    ))
latticePointList(Polyhedron, List) := (P,f) -> (
    -- f is a sorted list of integer indices of the vertices, giving a face of P
    -- returns the list of indices of lattice point on f.
    V1 := vertexMatrix P;
    LP1 := matrix latticePointList P;
    V2 := vertexMatrix polar P;
    g := dualFace(P,f);
    positions(entries(LP1 * V2_g), x -> all(x, x1 -> x1 == -1))
    )

latticePointListNew = method()
latticePointListNew Polyhedron := (cacheValue symbol TCILatticePointList) (P -> (
    -- this reorders the lattice points via dimension of smallest face containing them
    Q := P; -- use Q for calling functions in Polyhedra, just for doc...
    (A,b) := halfspaces Q;
    (A, b) = (lift(A, ZZ), lift(b, ZZ));
    --elapsedTime lp := latticePoints Q;
    lp := normalizLatticePoints(A, b);
    L := entries transpose lp; -- already over ZZ...
    -- the following is our putative list of lattice points.
    ----L := sort for p in lp list flatten entries lift(p,ZZ);
    -- now we reorder this list, and set:
    --   TCILatticePointList
    --   TCILatticePointHash
    --   TCIInteriorLatticeHash
    elapsedTime L1 := elapsedTime for i from 0 to #L-1 list (
        f := minimalFace(P, L#i);
        {dim(P,f), L#i, f}
        );
    --L1 := sort for i from 0 to #L-1 list {faceDim(P,minimalFace(P,L#i)),L#i};
    L2 := L1/(x -> x#1); -- select the actual lattice point
    -- now set the hash tables:
    -- lattice point => index
    H0 := hashTable for i from 0 to #L2-1 list L2#i => i;
    P.cache.TCILatticePointHash = H0;
    -- face => interior lattice points
    H1 := partition(x -> last x, L1); -- partition on minimal face
    H2 := applyPairs(H1, (k,v) -> (k,v/(v1 -> H0#(v1#1))));
    P.cache.TCIInteriorLatticeHash = H2;
    L2
    ))


latticePointHash = method()
latticePointHash Polyhedron := P -> (
    latticePointList P;
    P.cache.TCILatticePointHash
    )

-- f is a sorted list of integer indices of the vertices, giving a face of P
-- returns the list of indices of lattice points in the relative interior of f.
interiorLatticePointList = method()
interiorLatticePointList(Polyhedron, List) := (P,f) -> (
    L := latticePointList P;
    H := P.cache.TCIInteriorLatticeHash;
    if H#?f then H#f else {}
    )

-- number of interior points in the dual face
genus(Polyhedron, List) := (P,f) -> # interiorLatticePointList(polar P, dualFace(P,f))

annotatedFaces = method()
annotatedFaces Polyhedron := List => (P1) -> (
    P2 := polar P1;
    sort for f in faceList P1 list (
        {dim(P1,f), 
            f, 
            latticePointList(P1,f), 
            # interiorLatticePointList(P1,f), 
            # interiorLatticePointList(P2, dualFace(P1,f))
            }
      )
    )
-- Returns a list for each face of P1 of dimension i:
-- {faceIndices, all lattice pts, #interior lattice pts, #interior lattice pts in dual face of P2}
annotatedFaces(ZZ,Polyhedron) := List => (i,P1) -> (
    P2 := polar P1;
    sort for f in faceList(i,P1) list (
        {f, 
            latticePointList(P1,f), 
            # interiorLatticePointList(P1,f), 
            # interiorLatticePointList(P2, dualFace(P1,f))
            }
      )
    )

latticePointsAndDimensions = method()
latticePointsAndDimensions Polyhedron := P2 -> (
    LP := latticePointList P2;
    LPdim := for lp in LP list dim(P2, minimalFace(P2, lp));
    (LP, LPdim))


-- private function for isomorphisms
partialPermutations = (elems, num) -> (
    if num == 1 then return elems/(a -> {a});
    flatten for i from 0 to #elems-1 list for p in partialPermutations(drop(elems,{i,i}), num-1)
      list
        prepend(elems#i, p)
    )

isomorphisms = method()

isomorphisms(Polyhedron, Polyhedron, List, List) := (P, Q, annotatedFacesP, annotatedFacesQ) -> (
    nrows := numrows vertexMatrix P;
    if nrows != dim P or nrows != dim Q or nrows != numrows vertexMatrix Q
    then error "expected polytoeps to be full dimensional and same dimension";
    
    -- Step 1. Find a facet of P with the smallest size.
    facetsP := for f in annotatedFacesP list if f#0 != nrows-1 then continue else f#1;
    minsizeP := facetsP/length//min;
    facetsMinsizeP := select(facetsP, f -> #f === minsizeP);
    facetA := first facetsMinsizeP;

    -- Step 2. Find all facets of Q with this smallest size minsizeP, or return {}.
    facetsQ := for f in annotatedFacesQ list if f#0 != nrows-1 then continue else f#1;
    minsizeQ := facetsQ/length//min;
    if minsizeQ =!= minsizeP then return {};
    facetsMinsizeQ := select(facetsQ, f -> #f === minsizeP);

    -- Now find a subset of nrows elements if facetA which are full dimensional
    if #facetA > nrows then (
        -- we need to take a subset of these of size nrows that have full rank.
        -- we then call these facetA again.  We don't actually need facetA again,
        -- the only thing we use is Ainv.
        C := ((vertexMatrix P)_facetA) ** QQ;
        facetA = facetA _ (columnRankProfile mutableMatrix C);
        if #facetA != nrows then error "my logic is missing a case";
        );
    A := (vertexMatrix P)_facetA;
    Ainv := (A ** QQ)^-1;

    -- now we loop through all possible maps from facetA to other facets,
    -- and if it gives an integer matrix, we add it to the list.
    vertsP := (vertexList P)/(v -> transpose matrix {v});
    vertsQ := (vertexList Q)/(v -> transpose matrix {v});
    hashQ := hashTable for i from 0 to #vertsQ-1 list vertsQ#i => i;
    isos := flatten for f in facetsMinsizeQ list (
        for perm in partialPermutations(f, nrows) list (
            B := (vertexMatrix Q)_perm;
            M := B * Ainv;
            try (M = lift(M, ZZ)) else continue;
            if all(vertsP, v -> hashQ#?(M * v)) then M else continue
            )
        );
    isos
    )

isomorphisms(Polyhedron, Polyhedron) := (P, Q) ->
    isomorphisms(P, Q, annotatedFaces P, annotatedFaces Q)

automorphisms = method(Options => true) -- (ReflexivePolytope has the option Limit)
automorphisms Polyhedron := {} >> opts -> P -> isomorphisms(P, P)

///
-- This is code to test where things stand for speed.
-- TODO: update this to include the latest lattice point code.
  restart
  debug needsPackage "StringTorics"
  topes = kreuzerSkarke 3;

  P1s = elapsedTime for tope in topes list elapsedTime (
        convexHull matrix tope
        ); -- .25s

  P2s = elapsedTime for P1 in P1s list elapsedTime (
        polar P1
        ); -- .7s

  LPs = elapsedTime for P2 in P2s list elapsedTime (
        latticePointList P2
        ); -- 29.6s

  LPs = elapsedTime for P2 in P2s list elapsedTime (
        latticePoints P2
        ); -- 9 sec

  iLP2s = elapsedTime for P2 in P2s list elapsedTime (
        interiorLatticePoints P2
        ); -- 6 sec
    
  LP1s = elapsedTime for P1 in P1s list elapsedTime (
        latticePoints P1
        ); -- 20 sec.

  iLP1s = elapsedTime for P1 in P1s list elapsedTime (
        interiorLatticePoints P1 -- this is expensive!
        ); -- 84.9 sec
    
    
  Qs = elapsedTime for P2 in P2s list elapsedTime (
        cyPolytope P2
        ); -- .45 s

  -- here we put these together
  Qs = elapsedTime for tope in topes list elapsedTime (
        cyPolytope tope
        ); -- 33.2s
    

  debug Polyhedra    
  peek Qs_0 .cache
  peek Qs_0 .cache#"N polytope".cache
  peek Qs_0 .cache#"N polytope".cache.computedPolar.cache

  
  Ps = elapsedTime for Q in Qs list elapsedTime (
        polytope(Q, "N")
        ); -- .23s

  Ps = elapsedTime for Q in Qs list elapsedTime (
        latticePointList polytope(Q, "N")
        ); -- .2s
    
  aF = elapsedTime for Q in Qs list elapsedTime (
        annotatedFaces Q
        ); -- 76.4s, or 57.4s  STILL PRETTY LONG...

  autQs = elapsedTime for Q in Qs list elapsedTime (
        P := polytope(Q, "N");
        automorphisms P
        ); -- 62.0s after annotatedFaces.  Why so slow?
    
  for tope in topes list elapsedTime (
      Q := cyPolytope tope;
      P := polytope(Q, "N");
      ans := isomorphisms(P, P);
      if ans === null then (
        << "--- tope: " << label Q << " TOO LARGE FOR NOW" << endl
        )
      else
        << "--- tope: " << label Q << " #aut=" << #ans << " auts: " << netList ans << endl;
      ans
      );

  Q = cyPolytope topes_20
  Q = cyPolytope topes_0
  P = polytope(Q, "N")
  vertexList P
  annotatedFaces P
  isomorphisms(Q,Q)
///

-*
restart
needsPackage "StringTorics"
*-
TEST /// -- lattice points of a polytope, Nate MacFadden's code.
  H = matrix{{1, 1}, {-1, 0}, {0, -1}}
  rhs = transpose matrix {{1,1,1}}
  LP0 = boundedLatticePoints(H, rhs, Bound => 10, Limit => 10000)

  -- check this against Polyhedra
  P = polyhedronFromHData(H, rhs)
  LPofP = matrix{latticePoints P}
  assert(set entries transpose LP0 === set entries transpose LPofP)
///  

-*
restart
needsPackage "StringTorics"
*-
TEST ///
  ks = KSEntry "4 15  M:41 15 N:11 9 H:6,36 [-60] id:100
         1   0   0   0   0   0   2  -1  -1  -2   2   1  -2  -2   0
         0   1   0   0   0   0  -1   2  -1   2  -2  -2   1   0  -2
         0   0   1   1  -1  -1  -1  -1   2  -1  -1   0   0   1   1
         0   0   0   2  -2   0  -1  -1   2   0  -2  -2   2   2   0
         "
  Q = reflexivePolytope ks
  transpose matrix vertices Q
  Q' = polar Q

  -- objects to test and compare:
  -- Player #1: polytope polar to ks, with 11 vertices, 15 halfplane constraints
  P1 = polytope Q
  (first facets P1) * (vertices P1)
    assert(max flatten entries oo == 1)
  assert(numrows first facets P1 == 15)

  -- the following is tested against Polyhedra below.
  (A, b) = facets P1
  A = lift(A, ZZ)
  rhs = lift(b, ZZ)
  LP0 = boundedLatticePoints(A, rhs, Bound => 10, Limit => 10000)
  
  -- Player #2: A polytope constructed from facets directly.
  (A, b) = facets P1
  A = lift(A, ZZ)
  b = lift(b, ZZ)
  P2 = polyhedronFromHData(A, b)
  P1 == P2
  assert(vertices P2 === vertices P1)
  LP2 = entries transpose matrix{latticePoints P2}
  LP1 = entries transpose matrix{latticePoints P1}
  assert(LP2 === LP1)

  -- Now let's check that the lattice points of P2 match the new code.
  A * matrix LP0
    assert(max flatten entries(A * LP0) == 1)
  LP2 = matrix {latticePoints P1}
  assert(set entries transpose LP0 == set entries transpose LP2)

  -- d=4 dilation
  LP2d4 = matrix{latticePoints(4*P1)}
  LP0d4 = boundedLatticePoints(A, 4*rhs, Bound => 20, Limit => 10000)
  numcols LP0d4
  assert(set entries transpose LP2d4 === set entries transpose LP0d4)
  assert(numcols LP0d4 == 611)
///

-*
restart
needsPackage "StringTorics"
*-
TEST ///
  ks = KSEntry "4 9  M:11 9 N:58 14 H:50,6 [88] id:300
    1   -1    0    0    0    1    0   -1    2
    0    0    1    0   -1   -1    0    0   -1
    0    0    0    1   -1    0    0    1   -1
    0    0    0    0    0    0    1   -1    0
    "

  Q = reflexivePolytope ks
  P1 = polytope Q
  (first facets P1) * (vertices P1)
    assert(max flatten entries oo == 1)
  assert(numrows first facets P1 == 9)
  elapsedTime latticePoints Q

  -- Construct Ax <= b directly from P1.
  (A, b) = facets P1
  A = lift(A, ZZ)
  b = lift(b, ZZ)
  P2 = polyhedronFromHData(A, b)
  assert(P1 == P2)
  assert(vertices P2 === vertices P1)
  LP2 = entries transpose matrix{latticePoints P2}
  LP1 = entries transpose matrix{latticePoints P1}
  assert(LP2 === LP1)

  LP0 = boundedLatticePoints(A, b, Bound => 10, Limit => 10000)
  assert(max flatten entries(A * LP0) == 1)
  LP2 = matrix {latticePoints P1}
  assert(set entries transpose LP0 == set entries transpose LP2)

  elapsedTime LP1d = boundedLatticePoints(A, 5*b, Bound => 31*3, Limit => 100000);
  assert(numcols LP1d === 10026) -- the number is what the following line gives.
  -- elapsedTime matrix{latticePoints(5*P1)}; -- 11.7 sec too long! (2 June 2026).
///

-*
restart
needsPackage "StringTorics"
*-
TEST /// -- of rawFourierMotzkin, vs FourierMotzkin package.
  debug Core -- for rawFourierMotzkin, raw.
  needsPackage "FourierMotzkin"

  ks = KSEntry "4 9  M:11 9 N:58 14 H:50,6 [88] id:300
    1   -1    0    0    0    1    0   -1    2
    0    0    1    0   -1   -1    0    0   -1
    0    0    0    1   -1    0    0    1   -1
    0    0    0    0    0    0    1   -1    0
    "
  A = matrix ks
  A1 = A || matrix{{9:1}}

  B1 = rays dualCone posHull A1 -- dualCone is B1 s.t. (transpose A1) * A1 >= 0
  assert all(flatten entries ((transpose A1) * B1), a -> a >= 0)

  B1' = - first fourierMotzkin A1 -- columns of B1' are the same as columns of B1 (up to order)
  assert(set entries transpose B1 === set entries transpose B1')

  B1'' = - transpose map(ZZ, rawFourierMotzkin raw transpose A1)
  assert(set entries transpose B1 === set entries transpose B1'')

  A = matrix ks
  A1 = (A | A) || matrix{{18:1}}

  B1 = rays dualCone posHull A1 -- dualCone is B1 s.t. (transpose A1) * A1 >= 0
  (transpose A1) * B1

  B1' = - first fourierMotzkin A1 -- columns of B1' are the same as columns of B1 (up to order)
  assert(set entries transpose B1 === set entries transpose B1')

  B1'' = - transpose map(ZZ, rawFourierMotzkin raw transpose A1)
  assert(set entries transpose B1 === set entries transpose B1'')
///

TEST /// -- annotatedFaces, given a list of points.
 -- Idea: given a set of rays, we consider the first lattice point on each ray
 --  and we take the convex hull of these points.
 -- Then we compute P = convHull (these points).
 -- Then we find the annotated faces of P.
 -- Then we match the indices of vertices and lattice points of P with the given rays.
 -- However, I'm not quite sure what the answer means when the polytope isn't reflexive...
 -- So: each set of rays (i.e. all triangulations using these rays)
 --   gives its own annotatedFaces.
 needsPackage "StringTorics"
 tope = (kreuzerSkarke 3)_75
 Q = reflexive tope
 rys = rays Q
 rys = shuffle rys -- now let's say we want to use these directly...
 Q = reflexive transpose matrix rys
 rays Q -- different than rys
 P = convexHull transpose matrix rys
 vertices P
 latticePoints P

 P = polytope(Q, "N") 
 
 netList annotatedFaces Q

 transpose matrix rays Q
 matrix{latticePoints P}
 transpose matrix latticePointList P
 transpose matrix latticePoints Q
 transpose matrix rays Q
 ///
end--

