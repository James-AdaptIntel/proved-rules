import json,glob,math,sys
rows=[json.loads(l) for f in sorted(glob.glob(sys.argv[1]+'/c*.jsonl')) for l in open(f) if l.strip()]
rows.sort(key=lambda r:r['seed']); n=len(rows); size=rows[0]['size']
P=lambda pence_per_agreement: f"£{pence_per_agreement*1000/100:,.0f}"
print(f"REPEATED RUNS (the authors' own check, 15 December 2026)\n")
print(f"{n} synthetic books of {size:,} agreements each, default shape, seeds {rows[0]['seed']} to {rows[-1]['seed']}, each run through the rule under every scenario.")
print("For each book: `mean_pence` and `se_pence` exactly as `spreadOf` returns them. Figures below are per 1,000 agreements.")
print("'as_made' is the total; every other row is that scenario's change from the rules as made. Three of the rows are open readings the page's table does not show; they are here because they touch few agreements.\n")
print("PART 1. One book of 1,000 against the others\n")
for key in rows[0]['spread']:
    m=[r['spread'][key]['mean_pence'] for r in rows]; se=[r['spread'][key]['se_pence'] for r in rows]
    pooled=sum(m)/n; sd=math.sqrt(sum((x-pooled)**2 for x in m)/(n-1)); mse=sum(se)/n
    if mse==0: print(f"{key}: no change in any book"); continue
    a=sum(abs(x-pooled)<=2*s for x,s in zip(m,se))
    pairs=[(i,j) for i in range(n) for j in range(n) if i!=j]
    b=sum(abs(m[j]-m[i])<=2*se[i] for i,j in pairs)
    print(f"{key}\n  figure pooled over all {n} books: {P(pooled)}\n  standard deviation of the {n} books' figures: {P(sd)}; mean of the stated standard errors: {P(mse)}; ratio {sd/mse:.2f}\n  the pooled figure lies inside a book's own 'give or take' (2 standard errors): {a} of {n} books ({a/n:.0%})\n  another book's figure lies inside a book's own 'give or take': {b/len(pairs):.0%} of the {len(pairs):,} ordered pairs\n")
print("PART 2. A run of 4,000 (four books pooled) against single books of 1,000, rules as made\n")
key='as_made'; G=[rows[i:i+4] for i in range(0,n,4)]; inside=tot=0; ins_truth=0
allm=sum(r['spread'][key]['mean_pence'] for r in rows)/n
for g in G:
    gm=sum(r['spread'][key]['mean_pence'] for r in g)/4
    gse=math.sqrt(sum(r['spread'][key]['se_pence']**2 for r in g))/4   # se of the mean of 4,000, from the four books' own figures
    others=[r for r in rows if r not in g]
    inside+=sum(abs(r['spread'][key]['mean_pence']-gm)<=2*gse for r in others); tot+=len(others)
    ins_truth+=abs(gm-allm)<=2*gse
print(f"  {len(G)} runs of 4,000; mean 'give or take' {P(2*sum(math.sqrt(sum(r['spread'][key]['se_pence']**2 for r in g))/4 for g in G)/len(G))} per 1,000")
print(f"  the figure pooled over all {n*size:,} agreements lies inside the run's 'give or take': {ins_truth} of {len(G)} runs")
print(f"  a separate book of exactly 1,000 agreements has a total inside the run's 'give or take': {inside} of {tot} ({inside/tot:.0%})")
