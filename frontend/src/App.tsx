import React, { useEffect, useState } from 'react';
import './index.css';

function App() {
  const [greeting, setGreeting] = useState<string>('Loading...');

  useEffect(() => {
    // We will fetch from backend later
    setGreeting('Welcome to Callisto');
  }, []);

  return (
    <div className="app-container">
      <h1 className="title">{greeting}</h1>
      <p className="subtitle">React + .NET + Terraform + PostgreSQL</p>
    </div>
  );
}

export default App;
