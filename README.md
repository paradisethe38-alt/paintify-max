import React, { useRef, useState, useEffect, useCallback } from "react";
import { Card, CardContent } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Slider } from "@/components/ui/slider";
import { Input } from "@/components/ui/input";
import { motion } from "framer-motion";
import {
  Paintbrush,
  Eraser,
  Trash2,
  Download,
  Undo2,
  Redo2,
  Moon,
  Sun,
  Square,
  Circle,
  Sparkles,
} from "lucide-react";

export default function Paintify() {
  const canvasRef = useRef(null);
  const ctxRef = useRef(null);
  const history = useRef([]);
  const redoStack = useRef([]);

  const [drawing, setDrawing] = useState(false);
  const [tool, setTool] = useState("brush");
  const [color, setColor] = useState("#111111");
  const [size, setSize] = useState(6);
  const [darkMode, setDarkMode] = useState(false);
  const [username, setUsername] = useState("");

  /* ------------------------ Setup Canvas ------------------------ */

  useEffect(() => {
    const canvas = canvasRef.current;
    const ctx = canvas.getContext("2d");

    const resizeCanvas = () => {
      canvas.width = window.innerWidth * 0.85;
      canvas.height = 550;
      ctx.lineCap = "round";
      ctx.lineJoin = "round";
      saveSnapshot();
    };

    resizeCanvas();
    window.addEventListener("resize", resizeCanvas);
    ctxRef.current = ctx;

    return () => window.removeEventListener("resize", resizeCanvas);
  }, []);

  /* ------------------------ History ------------------------ */

  const saveSnapshot = useCallback(() => {
    const data = canvasRef.current.toDataURL();
    history.current.push(data);
    if (history.current.length > 40) history.current.shift();
    redoStack.current = [];
  }, []);

  const restoreSnapshot = (data) => {
    const img = new Image();
    img.src = data;
    img.onload = () => {
      ctxRef.current.clearRect(
        0,
        0,
        canvasRef.current.width,
        canvasRef.current.height
      );
      ctxRef.current.drawImage(img, 0, 0);
    };
  };

  const handleUndo = () => {
    if (history.current.length < 2) return;
    redoStack.current.push(history.current.pop());
    restoreSnapshot(history.current[history.current.length - 1]);
  };

  const handleRedo = () => {
    if (!redoStack.current.length) return;
    const state = redoStack.current.pop();
    history.current.push(state);
    restoreSnapshot(state);
  };

  /* ------------------------ Drawing ------------------------ */

  const getPosition = (e) => {
    const rect = canvasRef.current.getBoundingClientRect();
    if (e.touches) {
      return {
        x: e.touches[0].clientX - rect.left,
        y: e.touches[0].clientY - rect.top,
      };
    }
    return { x: e.nativeEvent.offsetX, y: e.nativeEvent.offsetY };
  };

  const startDrawing = (e) => {
    const { x, y } = getPosition(e);
    ctxRef.current.beginPath();
    ctxRef.current.moveTo(x, y);
    setDrawing(true);
  };

  const draw = (e) => {
    if (!drawing) return;

    const { x, y } = getPosition(e);
    const ctx = ctxRef.current;

    ctx.lineWidth = size;
    ctx.strokeStyle = tool === "eraser" ? "#ffffff" : color;

    if (tool === "square") {
      ctx.strokeRect(x - 35, y - 35, 70, 70);
    } else if (tool === "circle") {
      ctx.beginPath();
      ctx.arc(x, y, 35, 0, Math.PI * 2);
      ctx.stroke();
    } else {
      ctx.lineTo(x, y);
      ctx.stroke();
    }
  };

  const stopDrawing = () => {
    if (drawing) saveSnapshot();
    setDrawing(false);
  };

  /* ------------------------ Utilities ------------------------ */

  const clearCanvas = () => {
    ctxRef.current.clearRect(
      0,
      0,
      canvasRef.current.width,
      canvasRef.current.height
    );
    saveSnapshot();
  };

  const downloadImage = () => {
    const link = document.createElement("a");
    link.download = `${username || "paintify-art"}.png`;
    link.href = canvasRef.current.toDataURL();
    link.click();
  };

  const generateFunArt = () => {
    const ctx = ctxRef.current;
    for (let i = 0; i < 80; i++) {
      ctx.fillStyle = `hsl(${Math.random() * 360}, 80%, 55%)`;
      ctx.beginPath();
      ctx.arc(
        Math.random() * canvasRef.current.width,
        Math.random() * canvasRef.current.height,
        Math.random() * 30,
        0,
        Math.PI * 2
      );
      ctx.fill();
    }
    saveSnapshot();
  };

  /* ------------------------ UI ------------------------ */

  return (
    <div
      className={`min-h-screen flex flex-col items-center gap-6 p-6 transition-colors duration-300 ${
        darkMode
          ? "bg-zinc-900 text-white"
          : "bg-gradient-to-br from-blue-100 to-purple-200"
      }`}
    >
      <motion.h1
        initial={{ opacity: 0, y: -20 }}
        animate={{ opacity: 1, y: 0 }}
        className="text-4xl font-bold"
      >
        🎨 Paintify
      </motion.h1>

      <Card className="w-full max-w-6xl shadow-xl rounded-2xl">
        <CardContent className="flex flex-wrap gap-4 items-center p-6">
          <Input
            placeholder="Your name"
            value={username}
            onChange={(e) => setUsername(e.target.value)}
            className="w-40"
          />

          <input
            type="color"
            value={color}
            onChange={(e) => setColor(e.target.value)}
            className="w-10 h-10 rounded"
          />

          <Slider
            defaultValue={[6]}
            max={60}
            step={1}
            onValueChange={(v) => setSize(v[0])}
            className="w-32"
          />

          <Button onClick={() => setTool("brush")}><Paintbrush size={16} /></Button>
          <Button onClick={() => setTool("eraser")}><Eraser size={16} /></Button>
          <Button onClick={() => setTool("square")}><Square size={16} /></Button>
          <Button onClick={() => setTool("circle")}><Circle size={16} /></Button>

          <Button onClick={handleUndo}><Undo2 size={16} /></Button>
          <Button onClick={handleRedo}><Redo2 size={16} /></Button>
          <Button variant="destructive" onClick={clearCanvas}><Trash2 size={16} /></Button>
          <Button onClick={downloadImage}><Download size={16} /></Button>

          <Button onClick={() => setDarkMode(!darkMode)}>
            {darkMode ? <Sun size={16} /> : <Moon size={16} />}
          </Button>

          <Button onClick={generateFunArt}>
            <Sparkles size={16} />
          </Button>
        </CardContent>
      </Card>

      <Card className="shadow-2xl rounded-2xl">
        <CardContent className="p-4">
          <canvas
            ref={canvasRef}
            className={`rounded-xl cursor-crosshair ${
              darkMode ? "bg-zinc-800" : "bg-white"
            }`}
            onMouseDown={startDrawing}
            onMouseMove={draw}
            onMouseUp={stopDrawing}
            onMouseLeave={stopDrawing}
            onTouchStart={startDrawing}
            onTouchMove={draw}
            onTouchEnd={stopDrawing}
          />
        </CardContent>
      </Card>
    </div>
  );
}
