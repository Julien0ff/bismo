# Sert cle/serveur aux PC simulés, et rien qu'à eux. Usage : serveur.py <adresse du pont docker> (docker network inspect bridge)
import http.server,os,sys
ICI=os.path.dirname(os.path.abspath(__file__)); R=os.path.join(ICI,"../../cle/serveur"); L=os.path.join(ICI,"recu"); os.makedirs(L+"/s",exist_ok=True)
class H(http.server.SimpleHTTPRequestHandler):
    def __init__(s,*a): super().__init__(*a,directory=R)
    def do_GET(s):
        if s.path.startswith("/s/"):
            n=os.path.basename(s.path); f=os.path.join(ICI,"pose",n) if n=="p" else os.path.join(L,"s",n)
            if not os.path.exists(f): return s.send_error(404)
            d=open(f,"rb").read(); s.send_response(200); s.send_header("Content-Length",str(len(d))); s.end_headers(); s.wfile.write(d)
        else: super().do_GET()
    def do_PUT(s):
        n=os.path.basename(s.path); d=s.rfile.read(int(s.headers["Content-Length"])); open(os.path.join(L,n),"wb").write(d); s.send_response(201); s.end_headers()
import socketserver
class Z(http.server.ThreadingHTTPServer):
    allow_reuse_address=True
    def server_bind(s): socketserver.TCPServer.server_bind(s); s.server_name="bismo"; s.server_port=8088
Z((sys.argv[1],8088),H).serve_forever()
