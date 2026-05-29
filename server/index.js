const express = require('express');
const mongoose = require('mongoose');

const authRouter = require('./routes/auth');
const adminRouter = require('./routes/admin');
const productRouter = require('./routes/product');
const userRouter = require('./routes/user');

//init
const port = 3000;
const app = express();
const DB ="mongodb+srv://sayana:Sayana1$@cluster0.u8weubq.mongodb.net/?appName=Cluster0";

//middleware
app.use(express.json());
app.use(authRouter);
app.use(adminRouter);
app.use(productRouter);
app.use(userRouter);

//connections
mongoose.connect(DB).then(() => {
    console.log("Connection Successful");
}).catch(e => {
    console.log(e);
});




app.listen(port, "0.0.0.0", () => {
    console.log(`connected at port: ${port}`);
});