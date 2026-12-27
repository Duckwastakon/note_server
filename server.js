const express = require("express");
const { Sequelize, DataTypes } = require("sequelize");
const { configDotenv } = require("dotenv");
require("dotenv").config();

const app = express();
const Port = process.env.PORT || 3000;

app.use(express.json({limit: "10kb"}));

app.use(function(req, res, next) {
  res.header("Access-Control-Allow-Origin", "*");
  res.header("Access-Control-Allow-Headers", "Origin, X-Requested-With, Content-Type, Accept");
  next();
});

const sequelize = new Sequelize(process.env.URL, {
    dialect: "postgres",
    dialectOptions: {
        ssl: {
            require: true,
            rejectUnauthorized: false,
        },
    },

    logging: false
})

sequelize.sync().then(() => { console.log(`Connected`) }).catch((err) => { console.log(err) });

const post = sequelize.define("godotDatabase", {
    note_text: {
        type: DataTypes.STRING,
        allowNull: false,
    },
    pos_x: {
        type: DataTypes.INTEGER,
        allowNull: false,
    },
    pos_y: {
        type: DataTypes.INTEGER,
        allowNull: false,
    }
})

app.get("/", (req, res) => {
    res.json({msg: "database running"})
})

app.get("/all_notes", async (req, res) => {
    try {
        const all_notes = await post.findAll();

        console.log(all_notes)

        res.json(all_notes.map((note)=>({
            note_text: note.note_text,
            pos_x: note.pos_x, 
            pos_y: note.pos_y,
        })))
    } catch (err){
        console.log(err)
        res.json({err: "true"})
    }
})

app.post("/new_note", async (req, res) => {
    try {
    const { note_text, pos_x, pos_y } = req.body
    const NewPost = await post.create({ note_text: note_text, pos_x: pos_x, pos_y: pos_y });
    res.json({outcome: true})}
    catch (err){
        console.log(err)
        res.json({outcome: false})
    }
})


async function startServer() {
    try {
        await sequelize.authenticate();
        await sequelize.sync();
        app.listen(Port, () => {
            console.log(`Listening on port ${Port}`);
        });
    } catch (err) {
        console.error("Database connection failed:", err);
        process.exit(1);
    }
}

startServer();