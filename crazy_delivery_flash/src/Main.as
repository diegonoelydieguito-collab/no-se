package {
    import flash.display.Sprite;
    import flash.display.Shape;
    import flash.display.StageAlign;
    import flash.display.StageScaleMode;
    import flash.events.Event;
    import flash.events.KeyboardEvent;
    import flash.events.MouseEvent;
    import flash.text.TextField;
    import flash.text.TextFormat;
    import flash.ui.Keyboard;
    import flash.utils.getTimer;

    public class Main extends Sprite {
        private const W:int = 800, H:int = 450;
        private var scene:Sprite = new Sprite();
        private var player:Sprite;
        private var keys:Object = {};
        private var platforms:Array = [];
        private var coins:Array = [];
        private var hazards:Array = [];
        private var deliveries:Array = [];
        private var hud:TextField;
        private var message:TextField;
        private var title:TextField;
        private var state:String = "menu";
        private var px:Number = 70, py:Number = 300, vx:Number = 0, vy:Number = 0;
        private var onGround:Boolean = false;
        private var score:int = 0, lives:int = 3, level:int = 1;
        private var worldX:Number = 0;
        private var lastTime:int = 0;
        private var invuln:int = 0;

        public function Main() {
            stage.scaleMode = StageScaleMode.NO_SCALE;
            stage.align = StageAlign.TOP_LEFT;
            addChild(scene);
            stage.addEventListener(KeyboardEvent.KEY_DOWN, keyDown);
            stage.addEventListener(KeyboardEvent.KEY_UP, keyUp);
            drawMenu();
        }

        private function keyDown(e:KeyboardEvent):void {
            keys[e.keyCode] = true;
            if (state == "menu" && (e.keyCode == Keyboard.ENTER || e.keyCode == Keyboard.SPACE)) startGame();
            else if (state == "won" && e.keyCode == Keyboard.ENTER) { level++; startGame(); }
            else if (state == "lost" && e.keyCode == Keyboard.ENTER) { score=0; lives=3; level=1; startGame(); }
        }
        private function keyUp(e:KeyboardEvent):void { keys[e.keyCode] = false; }

        private function clearScene():void { while(scene.numChildren) scene.removeChildAt(0); }
        private function text(s:String, size:int, color:uint, x:Number, y:Number, width:Number, bold:Boolean=true):TextField {
            var t:TextField = new TextField();
            t.defaultTextFormat = new TextFormat("_sans", size, color, bold, null, null, null, null, "center");
            t.width=width; t.height=size+12; t.x=x; t.y=y; t.selectable=false; t.text=s;
            scene.addChild(t); return t;
        }
        private function drawMenu():void {
            clearScene(); background();
            text("CRAZY DELIVERY", 42, 0xFFFFFF, 130, 90, 540);
            text("EL REPARTO MAS LOCO DE LA CIUDAD", 17, 0xFFF06A, 150, 145, 500);
            var box:Sprite = new Sprite(); box.graphics.beginFill(0x15294A,0.92); box.graphics.drawRoundRect(205,205,390,112,18); box.graphics.endFill(); scene.addChild(box);
            text("ENTER o ESPACIO para jugar", 22, 0xFFFFFF, 220, 220, 360);
            text("Mover: A / D o flechas     Saltar: W / ↑ / ESPACIO", 14, 0xD8E8FF, 150, 330, 500, false);
            text("Recolectá monedas y entregá paquetes. ¡No choques!", 15, 0xFFFFFF, 130, 365, 540, false);
        }
        private function background():void {
            var bg:Shape = new Shape(); bg.graphics.beginFill(0x76D7F2); bg.graphics.drawRect(0,0,W,H); bg.graphics.endFill(); scene.addChild(bg);
            var sun:Shape = new Shape(); sun.graphics.beginFill(0xFFE36E); sun.graphics.drawCircle(690,70,35); sun.graphics.endFill(); scene.addChild(sun);
            for(var i:int=0;i<8;i++){
                var b:Shape=new Shape(); var bh:int=90+(i*37%130);
                b.graphics.beginFill(i%2?0x65A6C9:0x4E91B5); b.graphics.drawRect(i*115,255-bh,88,bh); b.graphics.endFill(); scene.addChild(b);
                for(var j:int=0;j<3;j++) for(var k:int=0;k<3;k++){
                    b.graphics.beginFill(0xD9F5FF,0.65); b.graphics.drawRect(i*115+12+k*23,270-bh+j*28,10,12); b.graphics.endFill();
                }
            }
            var ground:Shape=new Shape(); ground.graphics.beginFill(0x3AAB59); ground.graphics.drawRect(0,390,W,60); ground.graphics.endFill(); scene.addChild(ground);
            var road:Shape=new Shape(); road.graphics.beginFill(0x454B58); road.graphics.drawRect(0,405,W,45); road.graphics.endFill(); scene.addChild(road);
            for(i=0;i<10;i++){ var dash:Shape=new Shape(); dash.graphics.beginFill(0xFFF1A6); dash.graphics.drawRect(i*100+10,425,48,4); dash.graphics.endFill(); scene.addChild(dash); }
        }
        private function startGame():void {
            clearScene(); background();
            platforms=[]; coins=[]; hazards=[]; deliveries=[]; worldX=0;
            px=70; py=330; vx=0; vy=0; onGround=false; invuln=0;
            // Floating ledges and pickups
            for(var i:int=0;i<9;i++){
                addPlatform(180+i*170, 300-(i%3)*45, 95, 16);
                if(i%2==0) addCoin(220+i*170, 255-(i%3)*45);
                if(i%3==1) addHazard(330+i*170, 370);
            }
            addDelivery(730,330); addDelivery(1370,285); addDelivery(2050,330);
            player=new Sprite(); drawPlayer(); scene.addChild(player);
            hud=text("",16,0xFFFFFF,10,8,780); hud.defaultTextFormat=new TextFormat("_sans",16,0xFFFFFF,true);
            message=text("",20,0xFFFFFF,200,190,400);
            state="playing"; lastTime=getTimer();
            addEventListener(Event.ENTER_FRAME, loop);
        }
        private function addPlatform(x:Number,y:Number,w:Number,h:Number):void {
            var s:Sprite=new Sprite(); s.graphics.beginFill(0xF5A742); s.graphics.lineStyle(3,0x9B5425); s.graphics.drawRoundRect(0,0,w,h,8); s.graphics.endFill(); s.x=x; s.y=y; scene.addChild(s); platforms.push(s);
        }
        private function addCoin(x:Number,y:Number):void {
            var s:Sprite=new Sprite(); s.graphics.lineStyle(3,0xC27A00); s.graphics.beginFill(0xFFE34D); s.graphics.drawCircle(0,0,11); s.graphics.endFill();
            s.graphics.lineStyle(2,0xFFF7B0); s.graphics.drawCircle(0,0,6); s.x=x; s.y=y; scene.addChild(s); coins.push(s);
        }
        private function addHazard(x:Number,y:Number):void {
            var s:Sprite=new Sprite(); s.graphics.beginFill(0xE94B59); s.graphics.lineStyle(2,0x8E2030); s.graphics.drawRoundRect(0,0,32,25,7); s.graphics.endFill();
            s.graphics.beginFill(0xFFFFFF); s.graphics.drawCircle(9,9,4); s.graphics.drawCircle(23,9,4); s.graphics.endFill();
            s.graphics.beginFill(0x202030); s.graphics.drawCircle(10,9,2); s.graphics.drawCircle(24,9,2); s.graphics.endFill();
            s.x=x; s.y=y; scene.addChild(s); hazards.push(s);
        }
        private function addDelivery(x:Number,y:Number):void {
            var s:Sprite=new Sprite(); s.graphics.beginFill(0x8B5BD6); s.graphics.lineStyle(3,0x4D2B83); s.graphics.drawRoundRect(0,0,34,42,6); s.graphics.endFill();
            s.graphics.lineStyle(3,0xF8E7A1); s.graphics.moveTo(17,4); s.graphics.lineTo(17,38); s.graphics.moveTo(4,21); s.graphics.lineTo(30,21);
            s.x=x; s.y=y; scene.addChild(s); deliveries.push(s);
        }
        private function drawPlayer():void {
            player.graphics.clear();
            player.graphics.beginFill(0xFFCF4A); player.graphics.lineStyle(3,0x573D35);
            player.graphics.drawRoundRect(-13,-29,26,29,8); player.graphics.endFill();
            player.graphics.beginFill(0xF2A37A); player.graphics.drawCircle(0,-37,13); player.graphics.endFill();
            player.graphics.beginFill(0xFFFFFF); player.graphics.drawCircle(-5,-39,4); player.graphics.drawCircle(5,-39,4); player.graphics.endFill();
            player.graphics.beginFill(0x26334A); player.graphics.drawCircle(-5,-39,2); player.graphics.drawCircle(5,-39,2); player.graphics.endFill();
            player.graphics.beginFill(0xD94D58); player.graphics.drawRect(-12,-51,24,5); player.graphics.endFill();
        }
        private function loop(e:Event):void {
            if(state!="playing") return;
            var now:int=getTimer(); var dt:Number=Math.min(1.5,(now-lastTime)/16.67); lastTime=now;
            var left:Boolean=keys[Keyboard.LEFT]||keys[Keyboard.A], right:Boolean=keys[Keyboard.RIGHT]||keys[Keyboard.D];
            if(left) vx-=0.8*dt; if(right) vx+=0.8*dt; if(!left&&!right) vx*=Math.pow(0.78,dt);
            vx=Math.max(-5,Math.min(5,vx));
            if((keys[Keyboard.SPACE]||keys[Keyboard.UP]||keys[Keyboard.W])&&onGround){vy=-12;onGround=false;}
            vy+=0.62*dt; if(vy>13)vy=13;
            px+=vx*dt; py+=vy*dt;
            if(px<18)px=18;
            if(py>360){py=360;vy=0;onGround=true;} else onGround=false;
            for each(var p:Sprite in platforms){
                if(px+13>p.x&&px-13<p.x+p.width&&py>=p.y&&py-vy*dt<=p.y+5&&vy>=0){py=p.y;vy=0;onGround=true;}
            }
            if(invuln>0)invuln--;
            player.x=px; player.y=py; player.alpha=(invuln>0 && int(invuln/5)%2==0)?0.35:1;
            for each(var c:Sprite in coins){
                if(c.parent && Math.abs(px-c.x)<23&&Math.abs((py-20)-c.y)<28){scene.removeChild(c);score+=10;}
            }
            for each(var h:Sprite in hazards){
                h.x-=0.8*dt;
                if(invuln==0&&Math.abs(px-(h.x+16))<25&&Math.abs((py-15)-(h.y+12))<28){lives--;invuln=90;vx=-4;vy=-5;if(lives<=0){endGame(false);return;}}
            }
            for each(var d:Sprite in deliveries){
                if(d.parent && Math.abs(px-(d.x+17))<28&&Math.abs((py-18)-(d.y+21))<35){scene.removeChild(d);score+=50;}
            }
            // Camera scrolls when courier reaches the middle.
            if(px>430){var shift:Number=(px-430); px=430; worldX+=shift; for each(p in platforms)p.x-=shift; for each(c in coins)if(c.parent)c.x-=shift; for each(h in hazards)if(h.parent)h.x-=shift; for each(d in deliveries)if(d.parent)d.x-=shift; }
            if(deliveries.every(function(item:*, index:int, arr:Array):Boolean{return item.parent==null;})){endGame(true);return;}
            hud.text="PUNTOS: "+score+"     VIDAS: "+lives+"     NIVEL: "+level+"     ENTREGAS: "+(3-deliveries.filter(function(item:*,index:int,arr:Array):Boolean{return item.parent!=null;}).length)+"/3";
            if(px>W+40){endGame(true);}
        }
        private function endGame(win:Boolean):void {
            state=win?"won":"lost"; removeEventListener(Event.ENTER_FRAME,loop);
            var veil:Shape=new Shape(); veil.graphics.beginFill(0x101A32,0.78); veil.graphics.drawRect(0,0,W,H); veil.graphics.endFill(); scene.addChild(veil);
            text(win?"¡ENTREGAS COMPLETADAS!":"¡FIN DEL REPARTO!",34,0xFFFFFF,100,145,600);
            text("Puntuación: "+score,22,0xFFE36E,180,205,440);
            text(win?"ENTER para siguiente nivel":"ENTER para volver a empezar",18,0xFFFFFF,150,265,500);
        }
    }
}