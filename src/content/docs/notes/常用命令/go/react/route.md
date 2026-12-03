---
title: "route"
date: 2024-10-30
description: "BrowserRouter路由"
tags: [运维, 命令]
---
BrowserRouter路由

```
import { BrowserRouter, Route, Routes } from 'react-router-dom';  

const root = ReactDOM.createRoot(document.getElementById('root'));  
root.render(  
  <BrowserRouter>
    <Routes>
      <Route path="/" element={<App />} />
    </Routes> 
  </BrowserRouter> 
);
```

