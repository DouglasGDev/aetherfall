# Census do amostrador tools/carga_por_janela.ps1 sobre os logs *_carga.log.
# Existe porque a primeira contagem desta passada usou $NF num rodape alinhado e
# perdeu a unica linha de cinco digitos; aqui cada campo e lido por padrao, nao por posicao.
BEGIN { pids=0 }
/^AMOSTRA/ {
	# A linha "AMOSTRA t=- proj=" e cabecalho do amostrador, nao amostra: contada como
	# amostra ela deflaciona toda media em 1/n (24 lidas onde o STAMP diz 23).
	if ($0 ~ /^AMOSTRA t=-/) next
	n++
	if (match($0,/load=[0-9]+%/))      { L=substr($0,RSTART+5,RLENGTH-6)+0; lsum+=L; if(L>lmax)lmax=L }
	if (match($0,/ram_livre=[0-9]+/))  { R=substr($0,RSTART+10,RLENGTH-10)+0; rsum+=R; if(rmin==0||R<rmin)rmin=R }
	s=$0
	while (match(s,/pid=[0-9]+ cpu=[0-9]+%/)) {
		t=substr(s,RSTART,RLENGTH)
		pid=substr(t,5,index(t," cpu=")-5)+0
		cpu=substr(t,index(t,"cpu=")+4,length(t)-index(t,"cpu=")-4)+0
		if (cpu>pmax[pid]) pmax[pid]=cpu
		psum[pid]+=cpu
		if (!(pid in seen)) { seen[pid]=1; pids++; ordem[pids]=pid }
		s=substr(s,RSTART+RLENGTH)
	}
	s=$0
	while (match(s,/\[[a-zA-Z0-9_. #:-]+=[0-9]+%\]/)) {
		t=substr(s,RSTART+1,RLENGTH-2)
		gsub(/%/,"",t)
		i=index(t,"=")
		nome=substr(t,1,i-1); j=index(nome,":")
		alvo=(j>0)?substr(nome,1,j-1):nome
		v=substr(t,i+1)+0
		if (v>amax[alvo]) { amax[alvo]=v; awho[alvo]=nome }
		asum[alvo]+=v; acnt[alvo]++
		if (!(alvo in aseen)) { aseen[alvo]=1; an++; aordem[an]=alvo }
		s=substr(s,RSTART+RLENGTH)
	}
	# ram por pid: "pid=NNN cpu=NN% ram=NNNMB"
	s=$0
	while (match(s,/pid=[0-9]+ cpu=[0-9]+% ram=[0-9]+MB/)) {
		t=substr(s,RSTART,RLENGTH)
		pid=substr(t,5,index(t," ")-5)+0
		rr=substr(t,index(t,"ram=")+4,length(t)-index(t,"ram=")-5)+0
		if (rr>prmax[pid]) prmax[pid]=rr
		s=substr(s,RSTART+RLENGTH)
	}
}
END {
	printf "amostras=%d\n", n
	printf "load_max=%d%% load_media=%.1f%%\n", lmax, (n?lsum/n:0)
	printf "ram_livre_min=%dMB ram_livre_media=%.0fMB\n", rmin, (n?rsum/n:0)
	for (i=1;i<=pids;i++) { p=ordem[i]; printf "pid=%d cpu_max=%d%% cpu_media=%.1f%% ram_max=%dMB\n", p, pmax[p], psum[p]/n, prmax[p] }
	for (i=1;i<=an;i++) { a=aordem[i]; printf "alheia=%s pico=%d%% (%s) amostras=%d\n", a, amax[a], awho[a], acnt[a] }
}
