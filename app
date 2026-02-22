import React, { useRef, useState, useEffect } from "react";
import { Card, CardContent } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Slider } from "@/components/ui/slider";
import { Input } from "@/components/ui/input";
import { motion } from "framer-motion";
import {
  Paintbrush, Eraser, Trash2, Download, Undo2, Redo2,
  Moon, Sun, Square, Circle, Layers, Image as ImageIcon
} from "lucide-react";

export default function PaintifyMAX() {
  const canvasRef = useRef(null);
  const historyRef = useRef([]);
  const redoRef = useRef([]);

  const [isDrawing, setIsDrawing] = useState(false);
  const [color, setColor] = useState("#000000");
  const [brushSize, setBrushSize] = useState(5);
  const [tool, setTool] = useState("brush");
  const [username, setUsername] = useState("");
  const [darkMode, setDarkMode] = useState(false);
  const [premium, setPremium] = useState(false);
  const [aiMode, setAiMode] = useState(false);

  useEffect(() => {
    const canvas = canvasRef.current;
    canvas.width = window.innerWidth * 0.9;
    canvas.height = 600;
    saveState();
  }, []);

  const saveState = () => {
    const data = canvasRef.current.toDataURL();
    historyRef.current.push(data);
    if (historyRef.current.length > 30) historyRef.current.shift();
  };

  const restoreState = (data) => {
    const img = new Image();
    img.src = data;
    img.onload = () => {
      const ctx = canvasRef.current.getContext("2d");
      ctx.clearRect(0, 0, canvasRef.current.width, canvasRef.current.height);
      ctx.drawImage(img, 0, 0);
    };
  };

  const undo = () => {
    if (historyRef.current.length < 2) return;
    redoRef.current.push(historyRef.current.pop());
    restoreState(historyRef.current[historyRef.current.length - 1]);
  };

  const redo = () => {
    if (!redoRef.current.length) return;
    const state = redoRef.current.pop();
    historyRef.current.push(state);
    restoreState(state);
  };

  const getCoords = (e) => {
    const rect = canvasRef.current.getBoundingClientRect();
    if (e.touches) {
      return {
        x: e.touches[0].clientX - rect.left,
        y: e.touches[0].clientY - rect.top,
      };
    }
    return { x: e.nativeEvent.offsetX, y: e.nativeEvent.offsetY };
  };

  const startDraw = (e) => {
    const { x, y } = getCoords(e);
    const ctx = canvasRef.current.getContext("2d");
    ctx.beginPath();
    ctx.moveTo(x, y);
    setIsDrawing(true);
  };

  const draw = (e) => {
    if (!isDrawing) return;
    const { x, y } = getCoords(e);
    const ctx = canvasRef.current.getContext("2d");
    ctx.lineWidth = brushSize;
    ctx.lineCap = "round";
    ctx.strokeStyle = tool === "eraser" ? "#FFFFFF" : color;

    if (tool === "square") ctx.strokeRect(x - 40, y - 40, 80, 80);
    else if (tool === "circle") {
      ctx.beginPath();
      ctx.arc(x, y, 40, 0, Math.PI * 2);
      ctx.stroke();
    } else {
      ctx.lineTo(x, y);
      ctx.stroke();
    }
  };

  const stopDraw = () => {
    if (isDrawing) saveState();
    setIsDrawing(false);
  };

  const clearCanvas = () => {
    const ctx = canvasRef.current.getContext("2d");
    ctx.clearRect(0, 0, canvasRef.current.width, canvasRef.current.height);
    saveState();
  };

  const download = () => {
    const link = document.createElement("a");
    link.download = `${username || "paintify-max"}.png`;
    link.href = canvasRef.current.toDataURL();
    link.click();
  };

  const fakeAIArt = () => {
    const ctx = canvasRef.current.getContext("2d");
    for (let i = 0; i < 100; i++) {
      ctx.fillStyle = `hsl(${Math.random() * 360}, 100%, 50%)`;
      ctx.beginPath();
      ctx.arc(Math.random() * 800, Math.random() * 600, 20, 0, Math.PI * 2);
      ctx.fill();
    }
    saveState();
  };

  return (
    <div className={`${darkMode ? "bg-gray-900 text-white" : "bg-gradient-to-br from-blue-100 to-purple-200"} min-h-screen p-6 flex flex-col items-center gap-6`}>
      <motion.div initial={{ scale: 0 }} animate={{ scale: 1 }} transition={{ duration: 0.6 }}
        className="text-5xl font-extrabold flex items-center gap-3">
        🎨 Paintify MAX
      </motion.div>

      <Card className="w-full max-w-6xl text-center p-4 bg-yellow-100 border-2 border-dashed border-yellow-400">
        <CardContent>
          💰 Google AdSense Ready Banner — Monetize Here
        </CardContent>
      </Card>

      <Card className="w-full max-w-6xl p-6 rounded-2xl shadow-2xl">
        <CardContent className="flex flex-wrap gap-4 items-center">
          <Input placeholder="Your Name" value={username} onChange={(e) => setUsername(e.target.value)} className="w-40" />
          <input type="color" value={color} onChange={(e) => setColor(e.target.value)} className="w-10 h-10" />
          <Slider defaultValue={[5]} max={80} step={1} onValueChange={(v) => setBrushSize(v[0])} className="w-32" />

          <Button onClick={() => setTool("brush")}><Paintbrush className="w-4 h-4"/></Button>
          <Button onClick={() => setTool("eraser")}><Eraser className="w-4 h-4"/></Button>
          <Button onClick={() => setTool("square")}><Square className="w-4 h-4"/></Button>
          <Button onClick={() => setTool("circle")}><Circle className="w-4 h-4"/></Button>
          <Button onClick={undo}><Undo2 className="w-4 h-4"/></Button>
          <Button onClick={redo}><Redo2 className="w-4 h-4"/></Button>
          <Button onClick={clearCanvas} variant="destructive"><Trash2 className="w-4 h-4"/></Button>
          <Button onClick={download}><Download className="w-4 h-4"/></Button>
          <Button onClick={() => setDarkMode(!darkMode)}>{darkMode ? <Sun className="w-4 h-4"/> : <Moon className="w-4 h-4"/>}</Button>
          <Button onClick={() => setPremium(!premium)}><Layers className="w-4 h-4"/>Premium</Button>
          <Button onClick={() => { setAiMode(true); fakeAIArt(); }}><ImageIcon className="w-4 h-4"/>AI</Button>
        </CardContent>
      </Card>

      <Card className="rounded-2xl shadow-2xl">
        <CardContent>
          <canvas
            ref={canvasRef}
            className={`rounded-xl cursor-crosshair ${darkMode ? "bg-gray-800" : "bg-white"}`}
            onMouseDown={startDraw}
            onMouseMove={draw}
            onMouseUp={stopDraw}
            onMouseLeave={stopDraw}
            onTouchStart={startDraw}
            onTouchMove={draw}
            onTouchEnd={stopDraw}
          />
        </CardContent>
      </Card>

      <Card className="w-full max-w-6xl text-center p-4 bg-yellow-100 border-2 border-dashed border-yellow-400">
        <CardContent>
          🚀 Premium Subscription (Stripe) • ☁ Cloud Sync (Firebase) • 👥 Multiplayer Ready
        </CardContent>
      </Card>
    </div>
  );
}
